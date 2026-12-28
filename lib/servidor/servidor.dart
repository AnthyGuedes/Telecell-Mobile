import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm, Value;
import 'package:shelf/shelf.dart';

import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';
import '../regras/identificacao.dart';
import 'cofre.dart';
import 'copias.dart';
import 'portaria.dart';
import 'travas.dart';

/// Atende os aparelhos da loja.
///
/// Cada ação é uma operação com nome, em `POST /api/<operação>`. O navegador
/// pede a ação, e o servidor confere quem pediu, a trava da OS e as regras da
/// loja antes de gravar. A gravação e o registro de quem fez entram juntos.
class Servidor {
  static const nomeDoBiscoito = 'telecell';
  static const _tamanhoMaximo = 64 * 1024;

  final AppDatabase _db;
  final Handler? _site;
  final Copias? _copias;
  final Travas _travas;
  final Portaria portaria;
  final DateTime Function() _agora;

  Servidor(
    this._db, {
    Handler? site,
    Copias? copias,
    Cofre cofre = const Cofre(),
    DateTime Function() agora = DateTime.now,
  })  : _site = site,
        _copias = copias,
        _agora = agora,
        _travas = Travas(agora),
        portaria = Portaria(_db, cofre, agora);

  // ---------------------------------------------------------------------------
  // ENTRADA DOS PEDIDOS
  // ---------------------------------------------------------------------------

  Future<Response> atender(Request pedido) async {
    if (pedido.url.pathSegments.firstOrNull != 'api') {
      final resposta = await _site?.call(pedido) ?? Response.notFound('');
      // Sem isto o aparelho fica com a tela velha depois de uma atualização.
      return resposta.change(headers: {..._cabecalhos, 'cache-control': 'no-cache'});
    }
    try {
      return await _atenderOperacao(pedido);
    } on PerfilAberto catch (e) {
      return _json(409, {
        'motivo': e.motivo,
        'codigo': 'perfilAberto',
        'podeEncerrar': e.podeEncerrar,
      });
    } on CadastroMudou catch (e) {
      return _json(409, {
        'motivo': e.motivo,
        'codigo': 'cadastroMudou',
        'atual': e.atual.toJson(),
      });
    } on RegraException catch (e) {
      return _json(409, {'motivo': e.motivo});
    } on _Recusado catch (e) {
      return _json(e.status, {'motivo': e.motivo});
    } catch (e, pilha) {
      // Só o tipo do erro: a mensagem do banco pode trazer CPF e senha.
      stderr.writeln('${_agora()} erro em ${pedido.url.path}: ${e.runtimeType}\n$pilha');
      return _json(500, {'motivo': 'O servidor teve um erro. Nada foi gravado.'});
    }
  }

  static const _cabecalhos = {
    'x-content-type-options': 'nosniff',
    'x-frame-options': 'DENY',
    'referrer-policy': 'no-referrer',
  };

  static Response _json(int status, Object? corpo, {String? biscoito}) => Response(
        status,
        body: jsonEncode(corpo),
        headers: {
          ..._cabecalhos,
          'content-type': 'application/json; charset=utf-8',
          'cache-control': 'no-store',
          if (biscoito != null) 'set-cookie': biscoito,
        },
      );

  // O navegador guarda o bilhete sem deixar a página ler. 400 dias é o máximo
  // que ele aceita, e cada visita renova: o acesso não termina sozinho.
  static String _biscoito(String bilhete, {int dias = 400}) =>
      '$nomeDoBiscoito=$bilhete; Path=/; HttpOnly; SameSite=Strict; Max-Age=${dias * 86400}';

  Future<Response> _atenderOperacao(Request pedido) async {
    final nome = pedido.url.pathSegments.skip(1).join('/');
    if (pedido.method != 'POST') throw const _Recusado(405, 'Pedido inválido.');
    _exigirMesmaOrigem(pedido);
    final dados = await _lerCorpo(pedido);
    final noPc = _veioDoPc(pedido);
    final bilhete = _bilheteDe(pedido);
    final perfil = bilhete == null ? null : await portaria.quemE(bilhete);

    switch (nome) {
      case 'situacao':
        return _json(
          200,
          {
            'temDono': await portaria.temDono(),
            'noPc': noPc,
            'perfil': perfil == null ? null : _perfilJson(perfil),
          },
          biscoito: perfil == null ? null : _biscoito(bilhete!),
        );

      case 'criarDono':
        if (!noPc) {
          throw const RegraException('O perfil do dono só pode ser criado no PC do servidor.');
        }
        await portaria.criar(dados.texto('nome'), dados.senha('senha'), dono: true);
        return _entrar(pedido, dados, noPc: noPc);

      case 'entrar':
        return _entrar(pedido, dados, noPc: noPc);
    }

    if (perfil == null) throw const _Recusado(401, 'Entre com o seu perfil.');
    if (nome == 'sair') {
      await portaria.encerrar(perfil.id);
      _travas.soltarTodasDe(perfil.id);
      return _json(200, null, biscoito: _biscoito('', dias: 0));
    }
    final operacao = _operacoes[nome];
    if (operacao != null) return _json(200, await operacao(dados, perfil));

    final doDono = _operacoesDoDono[nome];
    if (doDono == null) throw const _Recusado(404, 'Esta operação não existe.');
    if (!perfil.dono) throw const _Recusado(403, 'Só o dono pode fazer isto.');
    // De longe, daria para desviar as cópias para outra pasta.
    if (nome == 'configurarCopias' && !noPc) {
      throw const RegraException('As pastas e a senha da cópia só mudam no PC do servidor.');
    }
    return _json(200, await doDono(dados, perfil));
  }

  Future<Response> _entrar(Request pedido, _Dados dados, {required bool noPc}) async {
    final encerrarOutro = dados.opcional<bool>('encerrarOutro') ?? false;
    final (perfil, bilhete) = await portaria.entrar(
      dados.texto('nome'),
      dados.senha('senha'),
      aparelho: descreverAparelho(pedido.headers['user-agent'] ?? ''),
      noPc: noPc,
      encerrarOutro: encerrarOutro,
    );
    if (encerrarOutro) _travas.soltarTodasDe(perfil.id);
    return _json(200, _perfilJson(perfil), biscoito: _biscoito(bilhete));
  }

  /// Outra página aberta no mesmo navegador não pode pedir nada aqui.
  static void _exigirMesmaOrigem(Request pedido) {
    final origem = pedido.headers['origin'];
    final tipo = pedido.headers['content-type'] ?? '';
    if (!tipo.startsWith('application/json') ||
        (origem != null && Uri.tryParse(origem)?.authority != pedido.headers['host'])) {
      throw const _Recusado(403, 'Pedido recusado.');
    }
  }

  static Future<_Dados> _lerCorpo(Request pedido) async {
    final bytes = <int>[];
    await for (final parte in pedido.read()) {
      bytes.addAll(parte);
      if (bytes.length > _tamanhoMaximo) throw const _Recusado(413, 'Pedido grande demais.');
    }
    try {
      return _Dados(jsonDecode(utf8.decode(bytes)) as Map<String, Object?>);
    } catch (_) {
      throw const _Recusado(400, 'Pedido inválido.');
    }
  }

  /// O endereço também precisa ser o do próprio PC: assim, uma página da
  /// internet aberta nele não se passa pelo dono.
  static bool _veioDoPc(Request pedido) {
    final conexao = pedido.context['shelf.io.connection_info'];
    return conexao is HttpConnectionInfo &&
        conexao.remoteAddress.isLoopback &&
        const {'localhost', '127.0.0.1'}.contains(pedido.requestedUri.host);
  }

  static String? _bilheteDe(Request pedido) {
    for (final parte in (pedido.headers['cookie'] ?? '').split(';')) {
      final corte = parte.indexOf('=');
      if (corte > 0 && parte.substring(0, corte).trim() == nomeDoBiscoito) {
        return parte.substring(corte + 1).trim();
      }
    }
    return null;
  }

  static Map<String, Object?> _perfilJson(Perfil perfil) =>
      {'id': perfil.id, 'nome': perfil.nome, 'dono': perfil.dono};

  // ---------------------------------------------------------------------------
  // OPERAÇÕES DE TODOS
  // ---------------------------------------------------------------------------

  late final Map<String, Future<dynamic> Function(_Dados, Perfil)> _operacoes = {
    'trocarSenha': (d, p) => portaria.trocarSenha(p, d.senha('atual'), d.senha('nova')),

    // Clientes
    'listarClientes': (d, p) async =>
        [for (final c in await _db.listarClientes()) c.toJson()],
    'buscarClientePorCpf': (d, p) async =>
        (await _db.buscarClientePorCpf(d.texto('cpf')))?.toJson(),
    'inserirCliente': (d, p) => _db.transaction(() async {
          final id = await _db.inserirCliente(ClientesCompanion.insert(
            nome: d.texto('nome'),
            telefone: d.texto('telefone'),
            cpf: d.texto('cpf'),
          ));
          await _registrar(p, 'Cadastrou o cliente ${d.texto('nome')}');
          return id;
        }),
    'atualizarCliente': (d, p) => _db.transaction(() async {
          final novo = d.cliente('cliente');
          await _db.atualizarCliente(novo, antes: d.cliente('antes'));
          await _registrar(p, 'Mudou o cadastro do cliente ${novo.nome}');
        }),
    'excluirCliente': (d, p) => _db.transaction(() async {
          final id = d.inteiro('id');
          final cliente = (await _db.listarClientes()).where((c) => c.id == id).firstOrNull;
          if (cliente == null) {
            throw const RegraException('Este cliente não está mais no cadastro.');
          }
          if ((await _db.listarOrdensComCliente(clienteId: id)).isNotEmpty) {
            throw const RegraException('Este cliente tem ordens de serviço. Exclua as ordens primeiro.');
          }
          await _db.excluirCliente(id);
          await _registrar(p, 'Apagou o cliente ${cliente.nome}', soDono: true);
        }),

    // Consultas
    'listarModelos': (d, p) => _db.listarModelos(),
    'volumePorModelo': (d, p) async => [
          for (final v in await _db.obterVolumePorModelo())
            {'modelo': v.modelo, 'volume': v.volume},
        ],
    'listarOrdens': (d, p) async => [
          for (final o in await _db.listarOrdensComCliente(clienteId: d.opcional('clienteId')))
            _ordemJson(o),
        ],
    'detalhesDaOrdem': (d, p) => _detalhes(d.inteiro('ordemId'), p),

    // Trava
    'travar': (d, p) async => _travar(d.inteiro('ordemId'), p),
    'renovarTrava': (d, p) async =>
        _travas.renovar(d.inteiro('ordemId'), d.inteiro('trava'), p),
    'soltarTrava': (d, p) async =>
        _travas.soltar(d.inteiro('ordemId'), d.inteiro('trava'), p),

    // Ordem de serviço
    'inserirOrdem': _inserirOrdem,
    'verSenha': (d, p) => _db.transaction(() async {
          final id = d.inteiro('ordemId');
          final ordem = (await _buscar(id)).ordem;
          await _registrar(p, 'Viu a senha do aparelho', ordemId: id);
          return ordem.senhaDesbloqueio;
        }),
    'salvarProposta': (d, p) => _mudar(d, p, (id) async {
          final valor = d.centavos('valor');
          await _db.salvarProposta(id, servico: d.texto('servico'), valorCentavos: valor);
          return 'Salvou a proposta de ${formatarReais(valor)}';
        }),
    'aprovarOrcamento': (d, p) => _mudar(d, p, (id) async {
          final valor = d.centavos('valor');
          await _db.aprovarOrcamento(id, servico: d.texto('servico'), valorCentavos: valor);
          return 'Registrou que o cliente aprovou ${formatarReais(valor)}';
        }),
    'recusarOrcamento': (d, p) => _mudar(d, p, (id) async {
          final valor = d.tem('valor') ? d.centavos('valor') : null;
          await _db.recusarOrcamento(id, diagnostico: d.texto('servico'), valorCentavos: valor);
          return 'Registrou que o cliente recusou'
              '${valor == null ? '' : ' ${formatarReais(valor)}'}';
        }),
    'aprovarNovoValor': (d, p) => _mudar(d, p, (id) async {
          final valor = d.centavos('valor');
          await _db.aprovarNovoValor(id, servico: d.texto('servico'), valorCentavos: valor);
          return 'Registrou que o cliente aprovou o novo valor, ${formatarReais(valor)}';
        }),
    'concluirReparo': (d, p) => _mudar(d, p, (id) async {
          final valor = d.centavos('valor');
          await _db.concluirReparo(id, servico: d.texto('servico'), valorCentavos: valor);
          return 'Concluiu o reparo por ${formatarReais(valor)}';
        }),
    'mudarStatus': (d, p) => _mudar(d, p, (id) async {
          await _db.mudarStatus(id, d.texto('status'));
          return 'Mudou o status para ${d.texto('status')}';
        }),
    'registrarPagamento': (d, p) => _mudar(d, p, (id) async {
          final valor = d.centavos('valor');
          final forma = FormaPagamento.values.asNameMap()[d.texto('forma')];
          if (forma == null) throw const _Recusado(400, 'Pedido inválido.');
          await _db.registrarPagamento(id, valorCentavos: valor, forma: forma);
          return 'Recebeu ${formatarReais(valor)} (${forma.rotulo})';
        }),
    'entregarAparelho': (d, p) => _mudar(d, p, (id) async {
          await _db.entregarAparelho(id);
          return 'Entregou o aparelho';
        }),
    'excluirPagamento': (d, p) => _mudar(d, p, soDono: true, (id) async {
          final pagamento = (await _db.listarPagamentos(id))
              .where((x) => x.id == d.inteiro('pagamentoId'))
              .firstOrNull;
          if (pagamento == null) {
            throw const RegraException('Este pagamento não existe mais.');
          }
          await _db.excluirPagamento(pagamento);
          return 'Apagou o pagamento de ${formatarReais(pagamento.valorCentavos)} '
              '(${pagamento.forma.rotulo})';
        }),
    'excluirOrdem': (d, p) => _mudar(d, p, soDono: true, (id) async {
          final o = await _buscar(id);
          await _db.excluirOrdem(id);
          return 'Apagou a ${o.ordem.tipoRegistro} #$id: ${o.nomeAparelho}, de ${o.cliente.nome}';
        }),
  };

  /// Toda mudança em uma OS passa por aqui: confere a trava, muda e registra.
  /// Ou entra tudo, ou nada.
  Future<void> _mudar(
    _Dados dados,
    Perfil perfil,
    Future<String> Function(int ordemId) mudanca, {
    bool soDono = false,
  }) =>
      _db.transaction(() async {
        final id = dados.inteiro('ordemId');
        _travas.exigir(id, dados.inteiro('trava'), perfil);
        final acao = await mudanca(id);
        await _registrar(perfil, acao, ordemId: id, soDono: soDono);
      });

  Future<int> _inserirOrdem(_Dados d, Perfil perfil) => _db.transaction(() async {
        final tipo = d.texto('tipo');
        if (tipo != TipoRegistro.os && tipo != TipoRegistro.orcamento) {
          throw const _Recusado(400, 'Pedido inválido.');
        }
        final textoImei = d.opcional<String>('imei');
        final imei = textoImei == null ? null : lerImei(textoImei);
        if (textoImei != null && imei == null) throw const RegraException(imeiInvalido);

        final fichaId = d.opcional<int>('aparelhoId');
        final AparelhosCompanion aparelho;
        String? senha = d.opcional<String>('senha')?.trim();
        if (fichaId != null) {
          aparelho = AparelhosCompanion(id: Value(fichaId), imei: Value(imei));
          // Sem senha nova, vale a da última vez, sem ela passar pela tela.
          senha ??= (await (_db.select(_db.ordensServico)
                    ..where((t) => t.aparelhoId.equals(fichaId))
                    ..orderBy([
                      (t) => OrderingTerm.desc(t.dataEntrada),
                      (t) => OrderingTerm.desc(t.id),
                    ])
                    ..limit(1))
                  .getSingleOrNull())
              ?.senhaDesbloqueio;
        } else {
          final clienteId = d.inteiro('clienteId');
          if (!(await _db.listarClientes()).any((c) => c.id == clienteId)) {
            throw const RegraException('Este cliente não está mais no cadastro.');
          }
          aparelho = AparelhosCompanion.insert(
            clienteId: clienteId,
            modelo: d.texto('modelo'),
            cor: arrumarTexto(d.texto('cor')),
            armazenamento: d.texto('armazenamento'),
            imei: Value(imei),
          );
        }
        if (senha == null || senha.isEmpty) {
          throw const RegraException('Informe a senha do aparelho.');
        }

        final direta = tipo == TipoRegistro.os;
        final id = await _db.inserirOrdem(
          OrdensServicoCompanion(
            tipoRegistro: Value(tipo),
            dataEntrada: Value(_agora()),
            senhaDesbloqueio: Value(senha),
            checkDisplay: Value(d.marcado('checkDisplay')),
            checkTouch: Value(d.marcado('checkTouch')),
            deixouChip: Value(d.marcado('deixouChip')),
            deixouPelicula: Value(d.marcado('deixouPelicula')),
            deixouCapinha: Value(d.marcado('deixouCapinha')),
            problemaRelatado: Value(d.texto('problema')),
            status: Value(direta ? StatusOrdem.emManutencao : StatusOrdem.pendente),
            servicoExecutado: direta ? Value(d.texto('servico')) : const Value.absent(),
            valorCentavos: direta ? Value(d.centavos('valor')) : const Value.absent(),
          ),
          aparelho: aparelho,
        );
        await _registrar(
          perfil,
          direta ? 'Abriu a OS por ${formatarReais(d.centavos('valor'))}' : 'Abriu o orçamento',
          ordemId: id,
        );
        return id;
      });

  Future<Map<String, Object?>> _travar(int ordemId, Perfil perfil, {bool tomar = false}) async {
    await _buscar(ordemId);
    final codigo = _travas.travar(ordemId, perfil, tomar: tomar);
    return {'trava': codigo, 'ocupadaPor': _travas.ocupadaPor(ordemId, perfil)};
  }

  Future<OrdemComCliente> _buscar(int id) async {
    final achada = (await _db.listarOrdensComCliente()).where((o) => o.ordem.id == id).firstOrNull;
    if (achada == null) throw const RegraException('Esta OS não existe mais.');
    return achada;
  }

  /// Tudo o que a tela da OS mostra, lido de uma vez. `null` se ela foi apagada.
  Future<Object?> _detalhes(int id, Perfil perfil) => _db.transaction(() async {
        final ordens = await _db.listarOrdensComCliente();
        final ordem = ordens.where((o) => o.ordem.id == id).firstOrNull;
        if (ordem == null) return null;
        final registros = await _lerRegistros(perfil, ordemId: id);
        return {
          'ordem': _ordemJson(ordem),
          'outrosConsertos': [
            for (final o in ordens)
              if (o.aparelho.id == ordem.aparelho.id && o.ordem.id != id) _ordemJson(o),
          ],
          'pagamentos': [for (final x in await _db.listarPagamentos(id)) x.toJson()],
          'aprovacao': (await _db.ultimaResposta(id, aprovado: true))?.toJson(),
          'recusa': (await _db.ultimaResposta(id, aprovado: false))?.toJson(),
          'registros': registros,
        };
      });

  /// A senha do aparelho não vai junto: ela só sai por `verSenha`, que anota
  /// quem viu.
  static Map<String, Object?> _ordemJson(OrdemComCliente o) => {
        'ordem': o.ordem.copyWith(senhaDesbloqueio: '').toJson(),
        'aparelho': o.aparelho.toJson(),
        'cliente': o.cliente.toJson(),
      };

  // ---------------------------------------------------------------------------
  // REGISTRO DE QUEM FEZ
  // ---------------------------------------------------------------------------

  Future<void> _registrar(Perfil perfil, String acao, {int? ordemId, bool soDono = false}) =>
      _db.into(_db.registros).insert(RegistrosCompanion.insert(
            ordemId: Value(ordemId),
            perfilId: perfil.id,
            acao: acao,
            soDono: Value(soDono),
            quando: _agora(),
          ));

  /// Com [ordemId], o que aconteceu na OS. Sem, o que não aparece em nenhuma
  /// OS: o que foi apagado, os cadastros e os perfis.
  Future<List<Map<String, Object?>>> _lerRegistros(Perfil perfil, {int? ordemId}) async {
    final nomes = {for (final (p, _) in await portaria.listar()) p.id: p.nome};
    final query = _db.select(_db.registros)
      ..where((t) => ordemId == null
          ? t.soDono.equals(true) | t.ordemId.isNull()
          : perfil.dono
              ? t.ordemId.equals(ordemId)
              : t.ordemId.equals(ordemId) & t.soDono.equals(false))
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(200);
    return [
      for (final r in await query.get())
        {
          'quem': nomes[r.perfilId],
          'acao': r.acao,
          'quando': r.quando.millisecondsSinceEpoch,
        },
    ];
  }

  // ---------------------------------------------------------------------------
  // OPERAÇÕES SÓ DO DONO
  // ---------------------------------------------------------------------------

  late final Map<String, Future<dynamic> Function(_Dados, Perfil)> _operacoesDoDono = {
    'listarPerfis': (d, p) async => [
          for (final (perfil, acesso) in await portaria.listar())
            {
              ..._perfilJson(perfil),
              'ativo': perfil.ativo,
              'aparelho': acesso?.aparelho,
              'desde': acesso?.desde.millisecondsSinceEpoch,
            },
        ],
    'criarPerfil': (d, p) async {
      final novo = await portaria.criar(d.texto('nome'), d.senha('senha'));
      await _registrar(p, 'Criou o perfil ${novo.nome}');
    },
    'novaSenha': (d, p) async {
      final perfil = await portaria.novaSenha(d.inteiro('perfilId'), d.senha('senha'));
      _travas.soltarTodasDe(perfil.id);
      await _registrar(p, 'Deu uma senha nova para ${perfil.nome}');
    },
    'ativarPerfil': (d, p) async {
      final ativo = d.marcado('ativo');
      final perfil = await portaria.ativar(d.inteiro('perfilId'), ativo);
      if (!ativo) _travas.soltarTodasDe(perfil.id);
      await _registrar(p, '${ativo ? 'Reativou' : 'Desativou'} o perfil ${perfil.nome}');
    },
    'encerrarAcesso': (d, p) async {
      final id = d.inteiro('perfilId');
      await portaria.encerrar(id);
      _travas.soltarTodasDe(id);
      final nome = (await portaria.listar()).where((x) => x.$1.id == id).firstOrNull?.$1.nome;
      await _registrar(p, 'Encerrou o acesso de $nome');
    },
    'tomarTrava': (d, p) => _travar(d.inteiro('ordemId'), p, tomar: true),
    'registroGeral': (d, p) => _lerRegistros(p),

    // Cópia de segurança
    if (_copias case final copias?) ...{
      'situacaoDasCopias': (d, p) async => copias.situacao(),
      'configurarCopias': (d, p) async {
        final senha = d.opcional<String>('senha');
        await copias.configurar(nuvem: d.texto('nuvem'), hd: d.texto('hd'), senha: senha);
        await _registrar(
          p,
          'Mudou ${senha == null ? 'as pastas' : 'as pastas ou a senha'} da cópia de segurança',
          soDono: true,
        );
        return null;
      },
      'copiarAgora': (d, p) async {
        await copias.copiar(Destino.nuvem);
        if (copias.ligado(Destino.hd)) await copias.copiar(Destino.hd);
        return null;
      },
    },
  };
}

/// Os dados de um pedido. O que falta ou vem do tipo errado é recusado aqui.
class _Dados {
  final Map<String, Object?> _mapa;

  _Dados(this._mapa);

  bool tem(String campo) => _mapa[campo] != null;

  T? opcional<T>(String campo) {
    final valor = _mapa[campo];
    if (valor is! T?) throw const _Recusado(400, 'Pedido inválido.');
    return valor;
  }

  T _exigido<T>(String campo) => opcional<T>(campo) ?? (throw const _Recusado(400, 'Pedido inválido.'));

  int inteiro(String campo) => _exigido<int>(campo);
  bool marcado(String campo) => _exigido<bool>(campo);
  String senha(String campo) => _exigido<String>(campo);

  /// Texto obrigatório, sem os espaços das pontas.
  String texto(String campo) {
    final valor = _exigido<String>(campo).trim();
    if (valor.isEmpty) throw const RegraException('Preencha todos os campos obrigatórios.');
    return valor;
  }

  int centavos(String campo) {
    final valor = inteiro(campo);
    if (valor < 0) throw const RegraException(valorInvalido);
    return valor;
  }

  Cliente cliente(String campo) {
    final dados = _Dados(_exigido<Map<String, Object?>>(campo));
    return Cliente(
      id: dados.inteiro('id'),
      nome: dados.texto('nome'),
      telefone: dados.texto('telefone'),
      cpf: dados.texto('cpf'),
    );
  }
}

class _Recusado implements Exception {
  final int status;
  final String motivo;

  const _Recusado(this.status, this.motivo);
}

/// "Celular Android (Chrome)", para a pessoa saber onde deixou o perfil aberto.
String descreverAparelho(String agente) {
  final aparelho = switch (agente) {
    _ when agente.contains('iPhone') => 'iPhone',
    _ when agente.contains('iPad') => 'iPad',
    _ when agente.contains('Android') && agente.contains('Mobile') => 'Celular Android',
    _ when agente.contains('Android') => 'Tablet Android',
    _ when agente.contains('Windows') => 'Computador com Windows',
    _ when agente.contains('Macintosh') => 'Mac ou iPad',
    _ => 'Outro aparelho',
  };
  final navegador = switch (agente) {
    _ when agente.contains('Edg') => 'Edge',
    _ when agente.contains('SamsungBrowser') => 'Samsung Internet',
    _ when agente.contains('Firefox') || agente.contains('FxiOS') => 'Firefox',
    _ when agente.contains('Chrome') || agente.contains('CriOS') => 'Chrome',
    _ when agente.contains('Safari') => 'Safari',
    _ => null,
  };
  return navegador == null ? aparelho : '$aparelho ($navegador)';
}
