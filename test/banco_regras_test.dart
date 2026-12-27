import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/regras/atendimento.dart';

/// Como a versão 1 do app criava o banco.
const _bancoVersao1 = [
  'CREATE TABLE "clientes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"nome" TEXT NOT NULL, "telefone" TEXT NOT NULL, "cpf" TEXT NOT NULL)',
  'CREATE TABLE "ordens_servico" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"cliente_id" INTEGER NOT NULL REFERENCES clientes (id), '
      '"tipo_registro" TEXT NOT NULL, "data_entrada" INTEGER NOT NULL, '
      '"marca_modelo" TEXT NOT NULL, "imei" TEXT NOT NULL, '
      '"senha_desbloqueio" TEXT NOT NULL, '
      '"check_display" INTEGER NOT NULL DEFAULT 0 CHECK ("check_display" IN (0, 1)), '
      '"check_touch" INTEGER NOT NULL DEFAULT 0 CHECK ("check_touch" IN (0, 1)), '
      '"problema_relatado" TEXT NOT NULL, "servico_executado" TEXT NULL, '
      '"valor" REAL NULL, "status" TEXT NOT NULL DEFAULT \'Aberta\')',
  "INSERT INTO clientes VALUES (1, 'Cliente Teste', '55999990000', '00000000000')",
  "INSERT INTO ordens_servico VALUES (7, 1, 'OS', 1766800000, 'Modelo X', "
      "'00000000000', '1234', 1, 1, 'Tela quebrada', 'Troca de tela', 450.5, "
      "'Em Manutenção')",
  'PRAGMA user_version = 1',
];

void main() {
  late AppDatabase db;
  late int cliente;

  // Cada teste usa bancos em memória separados, então o aviso não se aplica.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.comConexao(NativeDatabase.memory());
    cliente = await db.inserirCliente(ClientesCompanion.insert(
      nome: 'Cliente Teste',
      telefone: '55999990000',
      cpf: '00000000000',
    ));
  });

  tearDown(() => db.close());

  Future<int> abrir(String tipo, {double? valor, String? servico}) =>
      db.inserirOrdem(OrdensServicoCompanion.insert(
        clienteId: cliente,
        tipoRegistro: tipo,
        dataEntrada: DateTime.now(),
        marcaModelo: 'Modelo X',
        imei: '',
        senhaDesbloqueio: '',
        problemaRelatado: 'Tela quebrada',
        valor: Value(valor),
        servicoExecutado: Value(servico),
        status: Value(tipo == 'OS' ? 'Em Manutenção' : 'Pendente'),
      ));

  Future<OrdemDeServico> ler(int id) async =>
      (await db.listarOrdensPorCliente(cliente)).firstWhere((o) => o.id == id);

  Future<List<Aprovacao>> respostas(int id) =>
      (db.select(db.aprovacoes)..where((t) => t.ordemId.equals(id))).get();

  Future<int> orcamentoAprovado(int centavos) async {
    final id = await abrir('Orçamento');
    await db.aprovarOrcamento(id, servico: 'Troca de tela', valorCentavos: centavos);
    return id;
  }

  Matcher barrado(String motivo) => throwsA(isA<RegraException>()
      .having((e) => e.motivo, 'motivo', contains(motivo)));

  test('banco da versão 1 abre com os dados e segue até a entrega', () async {
    final antigo = AppDatabase.comConexao(NativeDatabase.memory(
      setup: (banco) => _bancoVersao1.forEach(banco.execute),
    ));
    addTearDown(antigo.close);

    final ordem = (await antigo.listarOrdensComCliente()).single;
    expect(ordem.cliente.nome, 'Cliente Teste');
    expect(ordem.ordem.id, 7);
    expect(ordem.ordem.valor, 450.5);

    // A OS antiga não tem aprovação guardada, então cobrar pede o registro.
    Future<void> concluir() =>
        antigo.concluirReparo(7, servico: 'Troca de tela', valorCentavos: 45050);
    await expectLater(concluir(), barrado('registre a nova aprovação'));
    await antigo.aprovarNovoValor(7, servico: 'Troca de tela', valorCentavos: 45050);
    await concluir();
    await antigo.registrarPagamento(7, valorCentavos: 45050, forma: FormaPagamento.pix);
    await antigo.entregarAparelho(7);
    expect((await antigo.listarOrdensComCliente()).single.ordem.status, 'Concluído');
  });

  test('OS aberta no balcão já nasce com o valor combinado aprovado', () async {
    final id = await abrir('OS', valor: 350, servico: 'Troca de bateria');
    final resposta = (await respostas(id)).single;
    expect(resposta.origem, OrigemResposta.balcao);
    expect(resposta.aprovado, isTrue);
    expect(resposta.valorCentavos, 35000);
  });

  group('aprovar orçamento', () {
    test('vira OS com o mesmo número e guarda valor e data', () async {
      final id = await abrir('Orçamento');
      expect(await respostas(id), isEmpty);
      await db.aprovarOrcamento(id, servico: 'Troca de tela', valorCentavos: 90000);

      final ordem = await ler(id);
      expect(ordem.tipoRegistro, 'OS');
      expect(ordem.status, 'Em Manutenção');
      expect(ordem.servicoExecutado, 'Troca de tela');
      expect(ordem.valor, 900);
      final resposta = (await respostas(id)).single;
      expect(resposta.valorCentavos, 90000);
      expect(resposta.servico, 'Troca de tela');
      expect(DateTime.now().difference(resposta.dataResposta).inMinutes, 0);
    });

    test('quem está com a tela antiga não desfaz a aprovação', () async {
      final id = await orcamentoAprovado(90000);
      await expectLater(
        db.recusarOrcamento(id, diagnostico: 'Tela', valorCentavos: 90000),
        barrado('já foi respondido'),
      );
      await expectLater(
        db.aprovarOrcamento(id, servico: 'Tela', valorCentavos: 100),
        barrado('já foi respondido'),
      );
      expect((await ler(id)).valor, 900);
      expect(await respostas(id), hasLength(1));
    });
  });

  group('salvar proposta', () {
    test('guarda diagnóstico e valor sem responder pelo cliente', () async {
      final id = await abrir('Orçamento');
      await db.salvarProposta(id, servico: 'Troca de tela', valorCentavos: 90000);

      final ordem = await ler(id);
      expect(ordem.status, 'Pendente');
      expect(ordem.servicoExecutado, 'Troca de tela');
      expect(ordem.valor, 900);
      expect(await respostas(id), isEmpty);
    });

    test('quem está com a tela antiga não muda o valor já aprovado', () async {
      final id = await orcamentoAprovado(90000);
      await expectLater(
        db.salvarProposta(id, servico: 'Tela', valorCentavos: 150000),
        barrado('já foi respondido'),
      );
      expect((await ler(id)).valor, 900);
    });
  });

  group('recusar orçamento', () {
    test('não cobra, guarda o valor orçado e libera a retirada', () async {
      final id = await abrir('Orçamento');
      await db.recusarOrcamento(id, diagnostico: 'Placa', valorCentavos: 70000);

      expect((await ler(id)).valor, 0);
      final resposta = (await respostas(id)).single;
      expect(resposta.aprovado, isFalse);
      expect(resposta.valorCentavos, 70000);

      await db.entregarAparelho(id);
      expect((await ler(id)).status, 'Concluído');
    });

    test('reabrir devolve o diagnóstico e o valor de antes', () async {
      final id = await abrir('Orçamento');
      await db.recusarOrcamento(id, diagnostico: 'Placa', valorCentavos: 70000);
      await db.mudarStatus(id, 'Pendente');

      final ordem = await ler(id);
      expect(ordem.status, 'Pendente');
      expect(ordem.servicoExecutado, 'Placa');
      expect(ordem.valor, 700);
    });
  });

  group('valor durante o conserto', () {
    test('maior que o aprovado só passa com nova aprovação', () async {
      final id = await orcamentoAprovado(90000);
      Future<void> concluir() =>
          db.concluirReparo(id, servico: 'Tela e bateria', valorCentavos: 110000);

      await expectLater(concluir(), barrado('O cliente aprovou R\$ 900,00.'));
      expect((await ler(id)).status, 'Em Manutenção');
      expect((await ler(id)).valor, 900);

      await db.aprovarNovoValor(id, servico: 'Tela e bateria', valorCentavos: 110000);
      await concluir();
      expect((await ler(id)).valor, 1100);
      expect(
        (await respostas(id)).map((r) => r.valorCentavos),
        [90000, 110000],
      );
    });

    test('desconto passa direto', () async {
      final id = await orcamentoAprovado(90000);
      await db.concluirReparo(id, servico: 'Tela', valorCentavos: 80000);
      expect((await ler(id)).valor, 800);
      expect((await respostas(id)).single.valorCentavos, 90000);
    });
  });

  test('botão de status não pula a aprovação', () async {
    final id = await abrir('Orçamento');
    await expectLater(db.mudarStatus(id, 'Em Manutenção'), barrado('Aprove ou recuse'));
    expect((await ler(id)).status, 'Pendente');
  });

  group('pagamento e entrega', () {
    test('sinal, resto em outra forma, e só então entrega', () async {
      final id = await orcamentoAprovado(90000);
      await db.registrarPagamento(id, valorCentavos: 20000, forma: FormaPagamento.pix);
      await db.concluirReparo(id, servico: 'Tela', valorCentavos: 90000);
      await expectLater(db.entregarAparelho(id), barrado('Faltam R\$ 700,00'));
      expect((await ler(id)).status, 'Aguardando Retirada');

      await expectLater(
        db.registrarPagamento(id, valorCentavos: 70001, forma: FormaPagamento.credito),
        barrado('Faltam só R\$ 700,00'),
      );
      await db.registrarPagamento(id, valorCentavos: 70000, forma: FormaPagamento.credito);
      await db.entregarAparelho(id);
      expect((await ler(id)).status, 'Concluído');
      expect(
        (await db.listarPagamentos(id)).map((p) => p.forma),
        [FormaPagamento.pix, FormaPagamento.credito],
      );
    });

    test('pagamento errado sai antes da entrega, e não depois', () async {
      final id = await orcamentoAprovado(10000);
      await db.registrarPagamento(id, valorCentavos: 1000, forma: FormaPagamento.dinheiro);
      await db.excluirPagamento((await db.listarPagamentos(id)).single);
      expect(await db.listarPagamentos(id), isEmpty);

      await db.registrarPagamento(id, valorCentavos: 10000, forma: FormaPagamento.dinheiro);
      await db.concluirReparo(id, servico: 'Tela', valorCentavos: 10000);
      await db.entregarAparelho(id);
      final pago = (await db.listarPagamentos(id)).single;
      await expectLater(db.excluirPagamento(pago), barrado('já foi entregue'));
      expect(await db.listarPagamentos(id), hasLength(1));
    });

    test('OS com pagamento não pode ser apagada; sem pagamento, pode', () async {
      final id = await orcamentoAprovado(10000);
      await db.registrarPagamento(id, valorCentavos: 5000, forma: FormaPagamento.debito);
      await expectLater(db.excluirOrdem(id), barrado('não pode ser apagada'));

      await db.excluirPagamento((await db.listarPagamentos(id)).single);
      await db.excluirOrdem(id);
      expect(await db.listarOrdensPorCliente(cliente), isEmpty);
      expect(await respostas(id), isEmpty);
      await expectLater(db.entregarAparelho(id), barrado('não existe mais'));
    });

    test('o banco recusa pagamento de uma OS que não existe', () async {
      await expectLater(
        db.into(db.pagamentos).insert(PagamentosCompanion.insert(
              ordemId: 999,
              valorCentavos: 100,
              forma: FormaPagamento.pix,
              dataPagamento: DateTime.now(),
            )),
        throwsA(anything),
      );
    });
  });
}
