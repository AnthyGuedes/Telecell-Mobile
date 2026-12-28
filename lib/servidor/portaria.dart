import 'dart:async';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/identificacao.dart';
import 'cofre.dart';

/// O perfil já está aberto em outro aparelho. [podeEncerrar] é só para o dono,
/// no PC do servidor.
class PerfilAberto extends RegraException {
  final bool podeEncerrar;

  const PerfilAberto(super.motivo, {required this.podeEncerrar});
}

/// Cuida de quem entra: perfis, senhas e o limite de um aparelho por perfil.
class Portaria {
  static const tamanhoMinimo = 8;
  static const maximoDeErros = 5;
  static const castigo = Duration(minutes: 1);

  final AppDatabase _db;
  final Cofre _cofre;
  final DateTime Function() _agora;

  final Map<String, _Erros> _erros = {};
  Future<void> _fila = Future.value();
  String? _resumoFalso;

  Portaria(this._db, this._cofre, this._agora);

  static String _chave(String nome) => arrumarTexto(nome).toLowerCase();

  static void _exigirSenha(String senha) {
    if (senha.length < tamanhoMinimo) {
      throw const RegraException('A senha precisa de pelo menos $tamanhoMinimo caracteres.');
    }
  }

  Future<bool> temDono() async => await _dono() != null;

  Future<Perfil?> _dono() =>
      (_db.select(_db.perfis)..where((t) => t.dono.equals(true))).getSingleOrNull();

  Future<Perfil> _buscar(int id) async {
    final perfil = await (_db.select(_db.perfis)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (perfil == null) throw const RegraException('Este perfil não existe.');
    return perfil;
  }

  Future<Perfil> criar(String nome, String senha, {bool dono = false}) async {
    final arrumado = arrumarTexto(nome);
    if (arrumado.isEmpty) throw const RegraException('Informe o nome.');
    _exigirSenha(senha);
    final resumo = await _cofre.resumir(senha);
    return _db.transaction(() async {
      if (dono && await temDono()) {
        throw const RegraException('O perfil do dono já existe.');
      }
      final igual = await (_db.select(_db.perfis)
            ..where((t) => t.chave.equals(_chave(nome))))
          .getSingleOrNull();
      if (igual != null) throw RegraException('Já existe o perfil ${igual.nome}.');
      return _db.into(_db.perfis).insertReturning(PerfisCompanion.insert(
            nome: arrumado,
            chave: _chave(nome),
            dono: Value(dono),
            senhaResumo: resumo,
          ));
    });
  }

  /// Uma tentativa por vez: quem mandar várias juntas não passa do limite de
  /// erros nem ocupa o PC com o cálculo da senha.
  Future<T> _umPorVez<T>(Future<T> Function() tarefa) {
    final resultado = _fila.then((_) => tarefa());
    _fila = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  /// Confere a senha e devolve o bilhete do aparelho.
  Future<(Perfil, String)> entrar(
    String nome,
    String senha, {
    required String aparelho,
    bool noPc = false,
    bool encerrarOutro = false,
  }) =>
      _umPorVez(() async {
        final chave = _chave(nome);
        final perfil = await (_db.select(_db.perfis)
              ..where((t) => t.chave.equals(chave)))
            .getSingleOrNull();
        await _conferir(chave, perfil, senha);

        final bilhete = sortearBilhete();
        await _db.transaction(() async {
          final aberto = await _acessoDe(perfil!.id);
          if (aberto != null) {
            final podeEncerrar = perfil.dono && noPc;
            if (!podeEncerrar || !encerrarOutro) {
              throw PerfilAberto(
                'Este perfil está aberto em outro aparelho: ${aberto.aparelho}, '
                'desde ${_diaEHora(aberto.desde)}. '
                '${perfil.dono ? 'Saia por lá, ou entre pelo PC do servidor.' : 'Saia por lá, ou peça ao dono para encerrar.'}',
                podeEncerrar: podeEncerrar,
              );
            }
            await encerrar(perfil.id);
          }
          await _db.into(_db.acessos).insert(AcessosCompanion.insert(
                perfilId: Value(perfil.id),
                bilheteResumo: resumirBilhete(bilhete),
                aparelho: aparelho,
                desde: _agora(),
              ));
        });
        return (perfil!, bilhete);
      });

  /// O mesmo aviso para nome e senha errados, para não contar quem tem perfil.
  Future<void> _conferir(String chave, Perfil? perfil, String senha) async {
    final agora = _agora();
    _erros.removeWhere((_, e) => !e.ate.isAfter(agora));
    if ((_erros[chave]?.quantos ?? 0) >= maximoDeErros) {
      throw const RegraException(
          '$maximoDeErros senhas erradas seguidas. Espere 1 minuto e tente de novo.');
    }
    // Sem perfil, calcula do mesmo jeito: a demora também não conta nada.
    final resumo = perfil?.senhaResumo ??
        (_resumoFalso ??= await _cofre.resumir(sortearBilhete()));
    final certa = await _cofre.confere(senha, resumo);
    if (certa && perfil != null && perfil.ativo) {
      _erros.remove(chave);
      return;
    }
    if (_erros.length >= 1000) _erros.remove(_erros.keys.first);
    final quantos = (_erros[chave]?.quantos ?? 0) + 1;
    _erros[chave] = _Erros(
      quantos,
      agora.add(quantos >= maximoDeErros ? castigo : const Duration(days: 1)),
    );
    throw const RegraException('Nome ou senha errados.');
  }

  Future<Acesso?> _acessoDe(int perfilId) =>
      (_db.select(_db.acessos)..where((t) => t.perfilId.equals(perfilId)))
          .getSingleOrNull();

  /// De quem é este bilhete, ou `null` se o acesso acabou.
  Future<Perfil?> quemE(String bilhete) async {
    final query = _db.select(_db.acessos).join([
      innerJoin(_db.perfis, _db.perfis.id.equalsExp(_db.acessos.perfilId)),
    ])
      ..where(_db.acessos.bilheteResumo.equals(resumirBilhete(bilhete)) &
          _db.perfis.ativo.equals(true));
    return (await query.getSingleOrNull())?.readTable(_db.perfis);
  }

  Future<void> encerrar(int perfilId) =>
      (_db.delete(_db.acessos)..where((t) => t.perfilId.equals(perfilId))).go();

  /// Os perfis e onde cada um está aberto.
  Future<List<(Perfil, Acesso?)>> listar() async {
    final query = _db.select(_db.perfis).join([
      leftOuterJoin(_db.acessos, _db.acessos.perfilId.equalsExp(_db.perfis.id)),
    ])
      ..orderBy([OrderingTerm.desc(_db.perfis.dono), OrderingTerm.asc(_db.perfis.chave)]);
    return [
      for (final linha in await query.get())
        (linha.readTable(_db.perfis), linha.readTableOrNull(_db.acessos)),
    ];
  }

  /// O dono dá uma senha nova. O acesso que estava aberto termina.
  Future<Perfil> novaSenha(int perfilId, String senha) async {
    _exigirSenha(senha);
    final perfil = await _buscar(perfilId);
    final resumo = await _cofre.resumir(senha);
    await _db.transaction(() async {
      await _gravar(perfilId, PerfisCompanion(senhaResumo: Value(resumo)));
      await encerrar(perfilId);
    });
    return perfil;
  }

  /// A própria pessoa troca a senha e continua no aparelho.
  Future<void> trocarSenha(Perfil perfil, String atual, String nova) => _umPorVez(() async {
        _exigirSenha(nova);
        final agora = await _buscar(perfil.id);
        await _conferir(agora.chave, agora, atual);
        final resumo = await _cofre.resumir(nova);
        await _gravar(perfil.id, PerfisCompanion(senhaResumo: Value(resumo)));
      });

  /// Quem sai da loja perde o acesso, e o que fez continua no registro.
  Future<Perfil> ativar(int perfilId, bool ativo) => _db.transaction(() async {
        final perfil = await _buscar(perfilId);
        if (perfil.dono) throw const RegraException('O perfil do dono não pode ser desativado.');
        await _gravar(perfilId, PerfisCompanion(ativo: Value(ativo)));
        if (!ativo) await encerrar(perfilId);
        return perfil;
      });

  /// Para quando o dono esquece a senha: só funciona no PC do servidor, pelo
  /// comando `nova-senha`.
  Future<void> novaSenhaDoDono(String senha) async {
    final dono = await _dono();
    if (dono == null) throw const RegraException('O perfil do dono ainda não foi criado.');
    await novaSenha(dono.id, senha);
  }

  Future<void> _gravar(int id, PerfisCompanion mudanca) =>
      (_db.update(_db.perfis)..where((t) => t.id.equals(id))).write(mudanca);
}

class _Erros {
  final int quantos;
  final DateTime ate;

  _Erros(this.quantos, this.ate);
}

String _diaEHora(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)} às ${dois(d.hour)}:${dois(d.minute)}';
}
