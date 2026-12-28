import 'dart:convert';
import 'dart:io';

import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/regras/atendimento.dart';
import 'package:aoo_clientes/servidor/arquivo.dart';
import 'package:aoo_clientes/servidor/copias.dart';
import 'package:aoo_clientes/servidor/servidor.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'apoio.dart';

const senhaDaCopia = 'copia-ficticia-1';

void main() {
  late Directory raiz;
  late Directory dados;
  late Directory nuvem;
  late Directory hd;
  late AppDatabase db;
  late DateTime relogio;
  late Copias copias;

  Copias abrir() => Copias(db, dados, cofre: cofreRapido, agora: () => relogio);

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    raiz = Directory.systemTemp.createTempSync('telecell_teste');
    [dados, nuvem, hd] = [
      for (final nome in ['dados', 'nuvem', 'hd']) Directory(p.join(raiz.path, nome))..createSync(),
    ];
    db = AppDatabase.comConexao(abrirArquivo(File(p.join(dados.path, 'telecell.db'))));
    relogio = DateTime(2026, 12, 28, 10);
    copias = abrir();
    await db.inserirCliente(ClientesCompanion.insert(
        nome: 'Cliente Teste', telefone: '55999990000', cpf: '000.000.000-00'));
  });

  tearDown(() async {
    await db.close();
    raiz.deleteSync(recursive: true);
  });

  Future<void> configurar({String? senha = senhaDaCopia}) =>
      copias.configurar(nuvem: nuvem.path, hd: hd.path, senha: senha);

  List<File> em(Directory pasta) =>
      pasta.listSync().cast<File>()..sort((a, b) => a.path.compareTo(b.path));

  Matcher regra(String motivo) =>
      throwsA(isA<RegraException>().having((e) => e.motivo, 'motivo', contains(motivo)));

  Future<String?> restaurar(File copia, File banco, {String senha = senhaDaCopia}) => restaurarCopia(
      copia: copia, senha: senha, banco: banco, cofre: cofreRapido, agora: () => relogio);

  test('a cópia não mostra nada sem a senha e volta inteira com ela', () async {
    await configurar();
    await copias.copiar(Destino.nuvem);
    final copia = em(nuvem).single;
    expect(p.basename(copia.path), 'telecell-2026-12-28-100000.tcbk');
    final texto = latin1.decode(copia.readAsBytesSync());
    expect(texto, isNot(contains('Cliente Teste')));
    expect(texto, isNot(contains('SQLite')));
    // A senha não fica guardada, nem o retrato aberto do banco.
    expect(File(p.join(dados.path, 'copias.json')).readAsStringSync(), isNot(contains(senhaDaCopia)));
    expect(File(p.join(dados.path, 'retrato.tmp')).existsSync(), isFalse);

    // Em outro PC, sem banco nenhum.
    final banco = File(p.join(raiz.path, 'outro', 'telecell.db'));
    expect(await restaurar(copia, banco), isNull);
    final voltou = AppDatabase.comConexao(abrirArquivo(banco));
    expect((await voltou.listarClientes()).single.nome, 'Cliente Teste');
    await voltou.close();
    expect(banco.parent.listSync().map((f) => p.basename(f.path)), ['telecell.db']);
  });

  test('restaurar guarda o banco de antes e pede para todos entrarem de novo', () async {
    final servidor = Servidor(db, cofre: cofreRapido, agora: () => relogio);
    await Navegador(servidor, noPc: true).fazer('criarDono', {'nome': 'Dono Teste', 'senha': senhaDeTeste});
    await configurar();
    await copias.copiar(Destino.nuvem);
    await db.inserirCliente(ClientesCompanion.insert(
        nome: 'Depois da Cópia', telefone: '55999990001', cpf: '111.111.111-11'));
    await db.close();

    final banco = File(p.join(dados.path, 'telecell.db'));
    final guardado = await restaurar(em(nuvem).single, banco);
    db = AppDatabase.comConexao(abrirArquivo(banco));
    expect(await db.listarClientes(), hasLength(1));
    expect(await db.select(db.perfis).get(), hasLength(1));
    expect(await db.select(db.acessos).get(), isEmpty);

    final antes = AppDatabase.comConexao(abrirArquivo(File(guardado!)));
    expect(await antes.listarClientes(), hasLength(2));
    await antes.close();
  });

  test('senha errada, arquivo mexido ou estranho: nada muda', () async {
    await configurar();
    await copias.copiar(Destino.nuvem);
    final banco = File(p.join(raiz.path, 'outro.db'))..writeAsStringSync('de antes');
    final copia = em(nuvem).single;
    await expectLater(restaurar(copia, banco, senha: 'outra-senha-123'), regra('senha está errada'));

    final bytes = copia.readAsBytesSync();
    for (final posicao in [6, 30, bytes.length ~/ 2, bytes.length - 1]) {
      final mexido = File(p.join(raiz.path, 'mexido'))
        ..writeAsBytesSync([...bytes]..[posicao] ^= 1);
      await expectLater(restaurar(mexido, banco), regra('estragado'));
    }
    final estranho = File(p.join(raiz.path, 'foto.jpg'))..writeAsStringSync('x' * 200);
    await expectLater(restaurar(estranho, banco), regra('não é uma cópia'));
    await expectLater(restaurar(File('nao-existe'), banco), regra('Não achei'));
    expect(banco.readAsStringSync(), 'de antes');
  });

  test('a diária sai depois das 18h, ou quando o PC ligar', () async {
    await copias.conferirHora(); // sem ajustes, não faz nada
    await configurar();
    await copias.conferirHora();
    expect(em(nuvem), hasLength(1)); // a primeira sai logo

    Future<int> depois(DateTime quando) async {
      relogio = quando;
      await copias.conferirHora();
      return em(nuvem).length;
    }

    expect(await depois(DateTime(2026, 12, 28, 17, 59)), 1);
    expect(await depois(DateTime(2026, 12, 28, 18)), 2);
    expect(await depois(DateTime(2026, 12, 28, 23)), 2);
    expect(await depois(DateTime(2026, 12, 29, 9)), 2);
    // Desligado na noite do dia 29: sai na manhã seguinte.
    expect(await depois(DateTime(2026, 12, 30, 9)), 3);
    // O programa foi fechado e aberto: lembra da última.
    copias = abrir();
    expect(await depois(DateTime(2026, 12, 30, 10)), 3);
    expect(await depois(DateTime(2027, 1, 1, 8)), 4);
  });

  test('a semanal espera o HD, e o dono é avisado', () async {
    await configurar();
    await copias.conferirHora();
    expect(em(hd), hasLength(1));
    final guardado = hd.renameSync(p.join(raiz.path, 'desligado'));

    relogio = DateTime(2027, 1, 3, 18, 30);
    await copias.conferirHora();
    expect(copias.situacao()['avisos'], isEmpty);
    relogio = DateTime(2027, 1, 4, 18, 30);
    await copias.conferirHora();
    expect(copias.situacao()['avisos'], [contains('ligue o HD externo')]);

    guardado.renameSync(hd.path);
    await copias.conferirHora();
    expect(em(hd), hasLength(2));
    expect(copias.situacao()['avisos'], isEmpty);
  });

  test('falha na nuvem aparece e tenta de novo em 10 minutos', () async {
    await configurar();
    nuvem.renameSync(p.join(raiz.path, 'sumiu'));
    await copias.conferirHora();
    expect(copias.situacao()['avisos'], [contains('pasta da nuvem falhou')]);
    nuvem.createSync();
    relogio = relogio.add(const Duration(minutes: 5));
    await copias.conferirHora();
    expect(em(nuvem), isEmpty);
    relogio = relogio.add(const Duration(minutes: 5));
    await copias.conferirHora();
    expect(em(nuvem), hasLength(1));
    expect(copias.situacao()['avisos'], isEmpty);
  });

  test('ficam as 30 mais novas, e nenhum outro arquivo é apagado', () async {
    await configurar();
    final foto = File(p.join(nuvem.path, 'foto.jpg'))..writeAsStringSync('x');
    final parecido = File(p.join(nuvem.path, 'telecell-2020-01-01-000000 (1).tcbk'))..writeAsStringSync('x');
    for (var dia = 1; dia <= 30; dia++) {
      File(p.join(nuvem.path, 'telecell-2026-11-${'$dia'.padLeft(2, '0')}-180000.tcbk')).writeAsStringSync('x');
    }
    await copias.copiar(Destino.nuvem);
    final nomes = em(nuvem).map((f) => p.basename(f.path)).toList();
    expect(nomes, hasLength(32));
    expect(nomes, isNot(contains('telecell-2026-11-01-180000.tcbk')));
    expect(foto.existsSync() && parecido.existsSync(), isTrue);
  });

  test('confere as pastas e a senha antes de aceitar', () async {
    Future<void> tentar(String a, String b, String? senha) => copias.configurar(nuvem: a, hd: b, senha: senha);
    await expectLater(tentar(nuvem.path, hd.path, null), regra('Crie a senha'));
    await expectLater(tentar(nuvem.path, hd.path, 'curta'), regra('12 caracteres'));
    await expectLater(tentar('nuvem', hd.path, senhaDaCopia), regra('pasta da nuvem'));
    await expectLater(tentar(nuvem.path, '${hd.path}x', senhaDaCopia), regra('HD ligado'));
    await expectLater(tentar(dados.path, hd.path, senhaDaCopia), regra('próprio banco'));
    await expectLater(tentar(nuvem.path, nuvem.path, senhaDaCopia), regra('diferentes'));
    expect(copias.situacao()['configurada'], isFalse);
    await expectLater(copias.copiar(Destino.nuvem), regra('Configure'));

    // Sem senha nova, a antiga continua abrindo as cópias novas.
    await configurar();
    await configurar(senha: null);
    await copias.copiar(Destino.hd);
    await restaurar(em(hd).single, File(p.join(raiz.path, 'novo.db')));
  });

  test('pelo servidor: só o dono, e os ajustes só no PC', () async {
    final servidor = Servidor(db, copias: copias, cofre: cofreRapido, agora: () => relogio);
    final pc = Navegador(servidor, noPc: true);
    await pc.fazer('criarDono', {'nome': 'Dono Teste', 'senha': senhaDeTeste});
    await pc.fazer('criarPerfil', {'nome': 'Ana', 'senha': senhaDeTeste});
    final ana = Navegador(servidor);
    await ana.entrar('Ana');
    for (final operacao in ['situacaoDasCopias', 'copiarAgora', 'configurarCopias']) {
      expect((await ana.pedir(operacao)).$1, 403);
    }
    final ajustes = {'nuvem': nuvem.path, 'hd': hd.path, 'senha': senhaDaCopia};
    await pc.fazer('sair');
    final celular = Navegador(servidor);
    await celular.entrar('Dono Teste');
    expect('${await celular.pedir('configurarCopias', ajustes)}', contains('só mudam no PC'));
    expect('${await celular.fazer('situacaoDasCopias')}', contains('não foi configurada'));

    await celular.fazer('sair');
    await pc.entrar('Dono Teste');
    await pc.fazer('configurarCopias', ajustes);
    await pc.fazer('copiarAgora');
    expect((em(nuvem).length, em(hd).length), (1, 1));
    final situacao = await pc.fazer('situacaoDasCopias');
    expect(situacao['avisos'], isEmpty);
    expect('$situacao', isNot(contains('chave')));
  });
}
