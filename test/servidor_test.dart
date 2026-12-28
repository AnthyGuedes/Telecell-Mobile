import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/servidor/cofre.dart';
import 'package:aoo_clientes/servidor/servidor.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart' as shelf;

import 'apoio.dart';

void main() {
  late AppDatabase db;
  late DateTime relogio;
  late Servidor servidor;
  late Navegador pc; // o dono, no PC do servidor
  late Navegador balcao; // Ana, no celular
  late Navegador bancada; // Beto, no tablet

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.comConexao(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 28, 10);
    servidor = Servidor(db, cofre: cofreRapido, agora: () => relogio);
    pc = Navegador(servidor, noPc: true, agente: 'Windows Chrome');
    balcao = Navegador(servidor);
    bancada = Navegador(servidor, agente: 'Android Chrome');
    await pc.fazer('criarDono', {'nome': 'Dono Teste', 'senha': senhaDeTeste});
    for (final (nome, aparelho) in [('Ana', balcao), ('Beto', bancada)]) {
      await pc.fazer('criarPerfil', {'nome': nome, 'senha': senhaDeTeste});
      await aparelho.entrar(nome);
    }
  });

  tearDown(() => db.close());

  void passar(Duration tempo) => relogio = relogio.add(tempo);

  Matcher recusado(int status, String motivo) => isA<(int, dynamic)>()
      .having((r) => r.$1, 'status', status)
      .having((r) => '${r.$2['motivo']}', 'motivo', contains(motivo));

  Future<int> cliente() async => await balcao.fazer(
      'inserirCliente', {'nome': 'Cliente Teste', 'telefone': '55999990000', 'cpf': '000.000.000-00'});

  Map<String, Object?> pedidoDeOs(int clienteId, {String tipo = 'OS'}) => {
        'tipo': tipo,
        'clienteId': clienteId,
        'modelo': 'Modelo X',
        'cor': 'Azul',
        'armazenamento': '64GB',
        'senha': '1234',
        'checkDisplay': true,
        'checkTouch': true,
        'deixouChip': false,
        'deixouPelicula': false,
        'deixouCapinha': false,
        'problema': 'Tela quebrada',
        'servico': 'Troca de tela',
        'valor': 10000,
      };

  Future<int> abrirOs({String tipo = 'OS'}) async =>
      await balcao.fazer('inserirOrdem', pedidoDeOs(await cliente(), tipo: tipo));

  Future<int> travar(Navegador quem, int id) async =>
      (await quem.fazer('travar', {'ordemId': id}))['trava'];

  group('entrada', () {
    test('sem perfil só dá para ver a situação', () async {
      final visitante = Navegador(servidor);
      expect(await visitante.fazer('situacao'), {'temDono': true, 'noPc': false, 'perfil': null});
      for (final operacao in ['listarClientes', 'listarOrdens', 'verSenha', 'listarPerfis', 'sair']) {
        expect(await visitante.pedir(operacao), recusado(401, 'Entre com o seu perfil'));
      }
    });

    test('o perfil do dono só nasce no PC do servidor, e uma vez', () async {
      final vazio = AppDatabase.comConexao(NativeDatabase.memory());
      addTearDown(vazio.close);
      final novo = Servidor(vazio, cofre: cofreRapido);
      const dados = {'nome': 'Intruso', 'senha': senhaDeTeste};
      expect(await Navegador(novo).pedir('criarDono', dados), recusado(409, 'só pode ser criado no PC'));
      expect(await Navegador(novo, noPc: true).fazer('criarDono', dados), containsPair('dono', true));
      expect(await Navegador(novo, noPc: true).pedir('criarDono', {...dados, 'nome': 'Outro'}),
          recusado(409, 'já existe'));
    });

    test('uma página da internet aberta no PC não se passa pelo dono', () async {
      final conexao = (await _pedidoCru(servidor, host: 'golpe.example', origem: 'http://golpe.example'));
      expect(conexao, contains('"noPc":false'));
      expect(await _pedidoCru(servidor, host: 'localhost:8080', origem: 'http://golpe.example'),
          contains('Pedido recusado'));
      expect(await _pedidoCru(servidor, host: 'localhost:8080', tipo: 'text/plain'),
          contains('Pedido recusado'));
      // Outro aparelho da rede que escreve "localhost" no pedido.
      expect(await _pedidoCru(servidor, host: 'localhost:8080', de: '192.168.0.66'),
          contains('"noPc":false'));
      expect(await _pedidoCru(servidor, host: 'localhost:8080'), contains('"noPc":true'));
    });

    test('só o dono cria perfis, encerra acessos e vê o que foi apagado', () async {
      for (final operacao in [
        'criarPerfil', 'novaSenha', 'ativarPerfil', 'encerrarAcesso', 'listarPerfis', 'tomarTrava', 'registroGeral',
      ]) {
        expect(await balcao.pedir(operacao), recusado(403, 'Só o dono'));
      }
      expect(await pc.pedir('criarPerfil', {'nome': ' ANA ', 'senha': senhaDeTeste}),
          recusado(409, 'Já existe o perfil Ana'));
      expect(await pc.pedir('criarPerfil', {'nome': 'Caio', 'senha': '1234567'}),
          recusado(409, 'pelo menos 8'));
    });

    test('o perfil abre em um aparelho por vez', () async {
      final outro = Navegador(servidor, agente: 'iPhone Safari');
      const ana = {'nome': 'Ana', 'senha': senhaDeTeste};
      expect(await outro.pedir('entrar', ana),
          recusado(409, 'aberto em outro aparelho: Celular Android (Chrome), desde 28/12 às 10:00'));
      // Meses depois, continua aberto no mesmo aparelho.
      passar(const Duration(days: 200));
      expect(await outro.pedir('entrar', ana), recusado(409, 'aberto em outro'));
      await balcao.fazer('listarClientes');

      await balcao.fazer('sair');
      expect(await balcao.pedir('listarClientes'), recusado(401, 'Entre'));
      await outro.entrar('Ana');

      // O dono solta o perfil de um aparelho perdido.
      final perfis = await pc.fazer('listarPerfis') as List;
      final id = perfis.firstWhere((p) => p['nome'] == 'Ana')['id'];
      expect(perfis.firstWhere((p) => p['nome'] == 'Ana')['aparelho'], 'iPhone (Safari)');
      await pc.fazer('encerrarAcesso', {'perfilId': id});
      expect(await outro.pedir('listarClientes'), recusado(401, 'Entre'));
      await balcao.entrar('Ana');
    });

    test('o dono preso só se solta pelo PC do servidor', () async {
      const dono = {'nome': 'Dono Teste', 'senha': senhaDeTeste, 'encerrarOutro': true};
      final celular = Navegador(servidor);
      expect(await celular.pedir('entrar', dono), recusado(409, 'entre pelo PC do servidor'));

      final outraJanela = Navegador(servidor, noPc: true);
      final (_, aviso) = await outraJanela.pedir('entrar', {...dono, 'encerrarOutro': false});
      expect(aviso, containsPair('podeEncerrar', true));
      await outraJanela.fazer('entrar', dono);
      expect(await pc.pedir('listarPerfis'), recusado(401, 'Entre'));

      // Nem no PC alguém da equipe derruba o próprio acesso de outro aparelho.
      expect(await Navegador(servidor, noPc: true)
          .pedir('entrar', {...dono, 'nome': 'Ana'}), recusado(409, 'peça ao dono'));
    });

    test('5 senhas erradas bloqueiam por 1 minuto, mesmo mandadas juntas', () async {
      await balcao.fazer('sair');
      final respostas = await Future.wait([
        for (var i = 0; i < 12; i++) balcao.pedir('entrar', {'nome': 'ana', 'senha': 'errada-$i'}),
      ]);
      final motivos = [for (final r in respostas) r.$2['motivo'] as String];
      expect(motivos.where((m) => m == 'Nome ou senha errados.'), hasLength(5));
      expect(motivos.where((m) => m.contains('Espere 1 minuto')), hasLength(7));

      expect(await balcao.pedir('entrar', {'nome': 'Ana', 'senha': senhaDeTeste}), recusado(409, 'Espere'));
      passar(const Duration(seconds: 61));
      await balcao.entrar('Ana');
      // Quem não tem perfil recebe o mesmo aviso.
      expect(await bancada.pedir('entrar', {'nome': 'Ninguém', 'senha': 'errada-0'}),
          recusado(409, 'Nome ou senha errados.'));
    });

    test('perfil desativado sai na hora e não entra', () async {
      final perfis = await pc.fazer('listarPerfis') as List;
      int id(String nome) => perfis.firstWhere((p) => p['nome'] == nome)['id'];
      await pc.fazer('ativarPerfil', {'perfilId': id('Ana'), 'ativo': false});
      expect(await balcao.pedir('listarClientes'), recusado(401, 'Entre'));
      expect(await balcao.pedir('entrar', {'nome': 'Ana', 'senha': senhaDeTeste}), recusado(409, 'errados'));
      await pc.fazer('ativarPerfil', {'perfilId': id('Ana'), 'ativo': true});
      await balcao.entrar('Ana');
      expect(await pc.pedir('ativarPerfil', {'perfilId': id('Dono Teste'), 'ativo': false}),
          recusado(409, 'não pode ser desativado'));
    });

    test('senha nova do dono encerra o acesso; a troca pela pessoa, não', () async {
      expect(await balcao.pedir('trocarSenha', {'atual': 'errada-1', 'nova': 'outra-senha'}),
          recusado(409, 'errados'));
      await balcao.fazer('trocarSenha', {'atual': senhaDeTeste, 'nova': 'outra-senha'});
      await balcao.fazer('listarClientes');

      final perfis = await pc.fazer('listarPerfis') as List;
      await pc.fazer('novaSenha', {
        'perfilId': perfis.firstWhere((p) => p['nome'] == 'Ana')['id'],
        'senha': senhaDeTeste,
      });
      expect(await balcao.pedir('listarClientes'), recusado(401, 'Entre'));
      await balcao.entrar('Ana');

      await servidor.portaria.novaSenhaDoDono('senha-recuperada');
      expect(await pc.pedir('listarPerfis'), recusado(401, 'Entre'));
      await pc.fazer('entrar', {'nome': 'dono teste', 'senha': 'senha-recuperada'});
    });

    test('o banco não guarda a senha nem o bilhete', () async {
      final perfis = await db.select(db.perfis).get();
      expect(perfis.map((p) => p.senhaResumo).toSet(), hasLength(3)); // sal próprio
      expect(perfis.every((p) => !p.senhaResumo.contains(senhaDeTeste)), isTrue);
      final bilhete = balcao.biscoito!.split('=').skip(1).join('=');
      expect((await db.select(db.acessos).get()).map((a) => a.bilheteResumo), isNot(contains(bilhete)));
      expect(await const Cofre().confere(senhaDeTeste, perfis.first.senhaResumo), isTrue);
    });
  });

  group('trava', () {
    test('a segunda pessoa vê quem está com a OS e não grava', () async {
      final id = await abrirOs();
      final minha = await travar(balcao, id);
      expect(await bancada.fazer('travar', {'ordemId': id}), {'trava': null, 'ocupadaPor': 'Ana'});
      final pagamento = {'ordemId': id, 'valor': 1000, 'forma': 'pix'};
      expect(await bancada.pedir('registrarPagamento', {...pagamento, 'trava': minha}),
          recusado(409, 'Ana está com esta OS aberta'));
      await balcao.fazer('registrarPagamento', {...pagamento, 'trava': minha});

      await balcao.fazer('soltarTrava', {'ordemId': id, 'trava': minha});
      await bancada.fazer('registrarPagamento', {...pagamento, 'trava': await travar(bancada, id)});
      expect(await db.listarPagamentos(id), hasLength(2));
    });

    test('toda operação que muda a OS exige a trava', () async {
      final id = await abrirOs();
      for (final operacao in [
        'salvarProposta', 'aprovarOrcamento', 'recusarOrcamento', 'aprovarNovoValor', 'concluirReparo',
        'mudarStatus', 'registrarPagamento', 'entregarAparelho', 'excluirPagamento', 'excluirOrdem',
      ]) {
        final dados = {
          'ordemId': id, 'servico': 'X', 'valor': 1, 'status': 'Pendente', 'forma': 'pix', 'pagamentoId': 1,
        };
        expect(await balcao.pedir(operacao, dados), recusado(400, 'inválido'), reason: operacao);
        expect(await balcao.pedir(operacao, {...dados, 'trava': 1}), recusado(409, 'Nada foi gravado'),
            reason: operacao);
      }
    });

    test('aparelho que dormiu e voltou não apaga o que o outro fez', () async {
      final id = await abrirOs();
      final antiga = await travar(balcao, id);
      passar(const Duration(seconds: 40));
      expect(await balcao.fazer('renovarTrava', {'ordemId': id, 'trava': antiga}), isTrue);
      passar(const Duration(seconds: 40));
      expect((await bancada.fazer('travar', {'ordemId': id}))['ocupadaPor'], 'Ana');

      passar(const Duration(seconds: 21)); // 61 s sem sinal da Ana
      final nova = await travar(bancada, id);
      await bancada.fazer('concluirReparo',
          {'ordemId': id, 'trava': nova, 'servico': 'Troca de tela e bateria', 'valor': 9000});
      await bancada.fazer('soltarTrava', {'ordemId': id, 'trava': nova});

      // A OS está livre, mas a tela da Ana é antiga.
      expect(await balcao.fazer('renovarTrava', {'ordemId': id, 'trava': antiga}), isFalse);
      expect(
        await balcao.pedir('concluirReparo',
            {'ordemId': id, 'trava': antiga, 'servico': 'Troca de tela', 'valor': 10000}),
        recusado(409, 'foi solta. Nada foi gravado'),
      );
      final ordem = (await db.listarOrdensComCliente()).single.ordem;
      expect((ordem.servicoExecutado, ordem.valorCentavos), ('Troca de tela e bateria', 9000));
    });

    test('a mesma pessoa em duas abas: só a última aberta grava', () async {
      final id = await abrirOs();
      final primeira = await travar(balcao, id);
      final segunda = await travar(balcao, id);
      final proposta = {'ordemId': id, 'valor': 1000, 'forma': 'pix'};
      expect(await balcao.pedir('registrarPagamento', {...proposta, 'trava': primeira}),
          recusado(409, 'Nada foi gravado'));
      await balcao.fazer('registrarPagamento', {...proposta, 'trava': segunda});
    });

    test('o dono toma a OS esquecida, e quem sai do sistema solta as suas', () async {
      final id = await abrirOs();
      final daAna = await travar(balcao, id);
      final doDono = (await pc.fazer('tomarTrava', {'ordemId': id}))['trava'];
      expect(await balcao.fazer('renovarTrava', {'ordemId': id, 'trava': daAna}), isFalse);
      await pc.fazer('soltarTrava', {'ordemId': id, 'trava': doDono});

      await travar(balcao, id);
      await balcao.fazer('sair');
      expect(await travar(bancada, id), isNotNull);
    });

    test('8 cobranças juntas da mesma OS: entra uma só', () async {
      final id = await abrirOs();
      final trava = await travar(balcao, id);
      final respostas = await Future.wait([
        for (var i = 0; i < 8; i++)
          balcao.pedir('registrarPagamento', {'ordemId': id, 'trava': trava, 'valor': 6000, 'forma': 'pix'}),
      ]);
      expect(respostas.where((r) => r.$1 == 200), hasLength(1));
      expect(await db.listarPagamentos(id), hasLength(1));
    });
  });

  test('duas pessoas mudam o mesmo cliente: a segunda é avisada', () async {
    await cliente();
    final visto = (await balcao.fazer('listarClientes') as List).single as Map<String, dynamic>;
    await bancada.fazer('atualizarCliente', {'antes': visto, 'cliente': {...visto, 'telefone': '55999990009'}});
    final (status, aviso) =
        await balcao.pedir('atualizarCliente', {'antes': visto, 'cliente': {...visto, 'nome': 'Nome Certo'}});
    expect((status, aviso['codigo'], aviso['atual']['telefone']), (409, 'cadastroMudou', '55999990009'));
    expect((await db.listarClientes()).single.nome, 'Cliente Teste');
  });

  group('registro', () {
    Future<List<String>> acoes(Navegador quem, int id) async => [
          for (final r in (await quem.fazer('detalhesDaOrdem', {'ordemId': id}))['registros'])
            '${r['quem']}: ${r['acao']}',
        ];

    test('a senha do aparelho só sai com registro de quem viu', () async {
      final id = await abrirOs();
      expect('${await balcao.fazer('listarOrdens')}', isNot(contains('1234')));
      expect('${await balcao.fazer('detalhesDaOrdem', {'ordemId': id})}', isNot(contains('1234')));
      // Ver não exige a trava: o técnico pode consultar uma OS ocupada.
      await travar(balcao, id);
      expect(await bancada.fazer('verSenha', {'ordemId': id}), '1234');
      expect(await acoes(balcao, id), ['Beto: Viu a senha do aparelho', 'Ana: Abriu a OS por R\$ 100,00']);
    });

    test('todos veem quem fez; o que foi apagado, só o dono', () async {
      final id = await abrirOs();
      final trava = {'ordemId': id, 'trava': await travar(balcao, id)};
      await balcao.fazer('registrarPagamento', {...trava, 'valor': 6000, 'forma': 'pix'});
      final pagamento = (await db.listarPagamentos(id)).single.id;
      await balcao.fazer('excluirPagamento', {...trava, 'pagamentoId': pagamento});

      expect(await acoes(bancada, id), ['Ana: Recebeu R\$ 60,00 (Pix)', 'Ana: Abriu a OS por R\$ 100,00']);
      expect((await acoes(pc, id)).first, 'Ana: Apagou o pagamento de R\$ 60,00 (Pix)');

      await balcao.fazer('excluirOrdem', trava);
      expect(await balcao.fazer('detalhesDaOrdem', {'ordemId': id}), isNull);
      final geral = await pc.fazer('registroGeral') as List;
      expect(geral.first['acao'], 'Apagou a OS #$id: Modelo X - Azul (64GB), de Cliente Teste');
    });

    test('mudança barrada por uma regra não deixa registro', () async {
      final id = await abrirOs();
      final trava = {'ordemId': id, 'trava': await travar(balcao, id)};
      expect(await balcao.pedir('entregarAparelho', trava), recusado(409, ''));
      expect(await balcao.pedir('registrarPagamento', {...trava, 'valor': 10001, 'forma': 'pix'}),
          recusado(409, 'Faltam só'));
      expect(await acoes(balcao, id), hasLength(1));
    });

    test('não dá para apagar pela OS travada o pagamento de outra', () async {
      final id = await abrirOs();
      final outra = await balcao.fazer('inserirOrdem', pedidoDeOs(1));
      await balcao.fazer('registrarPagamento',
          {'ordemId': outra, 'trava': await travar(balcao, outra), 'valor': 100, 'forma': 'pix'});
      final alheio = (await db.listarPagamentos(outra)).single.id;
      expect(
        await balcao.pedir(
            'excluirPagamento', {'ordemId': id, 'trava': await travar(balcao, id), 'pagamentoId': alheio}),
        recusado(409, 'não existe mais'),
      );
    });
  });

  group('cadastro da OS', () {
    test('aparelho que volta usa a senha da última vez, sem ela ir para a tela', () async {
      final id = await abrirOs();
      final ficha = (await db.listarOrdensComCliente()).single.aparelho.id;
      final deNovo = {...pedidoDeOs(1, tipo: 'Orçamento'), 'aparelhoId': ficha, 'senha': null};
      final nova = await balcao.fazer('inserirOrdem', deNovo);
      expect(nova, isNot(id));
      expect(await balcao.fazer('verSenha', {'ordemId': nova}), '1234');
    });

    test('o servidor confere os dados, mesmo sem a tela', () async {
      final os = pedidoDeOs(await cliente());
      for (final (errado, status, motivo) in [
        ({'tipo': 'Outro'}, 400, 'inválido'),
        ({'valor': -1}, 409, ''),
        ({'valor': '100'}, 400, 'inválido'),
        ({'senha': ' '}, 409, 'senha do aparelho'),
        ({'problema': '  '}, 409, 'obrigatórios'),
        ({'imei': '123'}, 409, '15 números'),
        ({'clienteId': 99}, 409, 'não está mais no cadastro'),
      ]) {
        expect(await balcao.pedir('inserirOrdem', {...os, ...errado}), recusado(status, motivo));
      }
      expect(await db.listarOrdensComCliente(), isEmpty);
      expect(await balcao.pedir('naoExiste'), recusado(404, 'não existe'));
    });

    test('cliente com OS não pode ser apagado', () async {
      await abrirOs();
      expect(await balcao.pedir('excluirCliente', {'id': 1}), recusado(409, 'tem ordens de serviço'));
    });
  });

  test('diz de que aparelho veio o acesso', () {
    expect(descreverAparelho('Mozilla/5.0 (Linux; Android 14) AppleWebKit Chrome/140 Mobile Safari'),
        'Celular Android (Chrome)');
    expect(descreverAparelho('Mozilla/5.0 (Windows NT 10.0) AppleWebKit Chrome/140 Safari Edg/140'),
        'Computador com Windows (Edge)');
    expect(descreverAparelho(''), 'Outro aparelho');
  });
}

/// Pede a situação como se viesse do próprio PC, com cabeçalhos escolhidos.
Future<String> _pedidoCru(
  Servidor servidor, {
  required String host,
  String? origem,
  String tipo = 'application/json',
  String de = '127.0.0.1',
}) async {
  final doPc = _ComCabecalhos(servidor, de, {'host': host, if (origem != null) 'origin': origem});
  final r = await doPc.post(Uri.parse('http://$host/api/situacao'), headers: {'content-type': tipo}, body: '{}');
  return r.body;
}

class _ComCabecalhos extends http.BaseClient {
  final Servidor servidor;
  final String de;
  final Map<String, String> extras;

  _ComCabecalhos(this.servidor, this.de, this.extras);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final r = await servidor.atender(shelf.Request(
      'POST',
      request.url,
      headers: {...request.headers, ...extras},
      body: request.finalize(),
      context: {'shelf.io.connection_info': conexaoDe(de)},
    ));
    return http.StreamedResponse(r.read(), r.statusCode);
  }
}
