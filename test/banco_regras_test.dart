import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/regras/atendimento.dart';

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

  /// Um aparelho que ainda não tem ficha.
  AparelhosCompanion novo({
    int? dono,
    String modelo = 'Modelo X',
    String cor = 'Azul',
    String? imei,
  }) =>
      AparelhosCompanion.insert(
        clienteId: dono ?? cliente,
        modelo: modelo,
        cor: cor,
        armazenamento: '128GB',
        imei: Value(imei),
      );

  Future<int> abrir(
    String tipo, {
    int? centavos,
    String? servico,
    AparelhosCompanion? aparelho,
  }) =>
      db.inserirOrdem(
        OrdensServicoCompanion(
          tipoRegistro: Value(tipo),
          dataEntrada: Value(DateTime.now()),
          senhaDesbloqueio: const Value(''),
          problemaRelatado: const Value('Tela quebrada'),
          valorCentavos: Value(centavos),
          servicoExecutado: Value(servico),
          status: Value(tipo == 'OS' ? 'Em Manutenção' : 'Pendente'),
        ),
        aparelho: aparelho ?? novo(),
      );

  Future<OrdemComCliente> lerTudo(int id) async =>
      (await db.listarOrdensComCliente()).firstWhere((o) => o.ordem.id == id);

  Future<OrdemDeServico> ler(int id) async => (await lerTudo(id)).ordem;

  Future<List<Aparelho>> fichas() => db.select(db.aparelhos).get();

  Future<List<Aprovacao>> respostas(int id) =>
      (db.select(db.aprovacoes)..where((t) => t.ordemId.equals(id))).get();

  Future<int> orcamentoAprovado(int centavos) async {
    final id = await abrir('Orçamento');
    await db.aprovarOrcamento(id, servico: 'Troca de tela', valorCentavos: centavos);
    return id;
  }

  Matcher barrado(String motivo) => throwsA(isA<RegraException>()
      .having((e) => e.motivo, 'motivo', contains(motivo)));

  group('cliente', () {
    ClientesCompanion outro(String cpf) => ClientesCompanion.insert(
        nome: 'Outra Pessoa', telefone: '55999990001', cpf: cpf);

    test('só existe um cadastro por CPF, com ou sem pontuação', () async {
      await expectLater(
        db.inserirCliente(outro('000.000.000-00')),
        barrado('Este CPF já é de Cliente Teste.'),
      );
      expect((await db.buscarClientePorCpf('000.000.000-00'))!.id, cliente);
      expect(await db.buscarClientePorCpf('11111111111'), isNull);

      // Digitado com pontos, é gravado só com os números.
      await db.inserirCliente(outro('111.111.111-11'));
      expect((await db.listarClientes()).map((c) => c.cpf), ['00000000000', '11111111111']);
    });

    test('o próprio banco recusa o CPF repetido', () async {
      await expectLater(db.into(db.clientes).insert(outro('00000000000')), throwsA(anything));
    });

    test('a correção do cadastro não pode usar o CPF de outro', () async {
      final id = await db.inserirCliente(outro('11111111111'));
      Future<Cliente> cadastro() async =>
          (await db.listarClientes()).firstWhere((c) => c.id == id);

      await expectLater(
        db.atualizarCliente((await cadastro()).copyWith(cpf: '00000000000')),
        barrado('já é de Cliente Teste'),
      );
      await db.atualizarCliente(
        (await cadastro()).copyWith(nome: 'Nome Certo', cpf: '111.111.111-11'),
      );
      expect((await cadastro()).nome, 'Nome Certo');
      expect((await cadastro()).cpf, '11111111111');
      expect((await cadastro()).cpfFormatado, '111.111.111-11');
    });

    test('quem está com o cadastro antigo não apaga a mudança do outro', () async {
      final visto = (await db.listarClientes()).single;
      await db.atualizarCliente(visto.copyWith(telefone: '55999990009'), antes: visto);

      final meu = visto.copyWith(nome: 'Nome Certo');
      await expectLater(
        db.atualizarCliente(meu, antes: visto),
        throwsA(isA<CadastroMudou>()
            .having((e) => e.atual.telefone, 'atual', '55999990009')
            .having((e) => e.motivo, 'motivo', contains('55999990009'))),
      );
      final atual = (await db.listarClientes()).single;
      expect((atual.nome, atual.telefone), ('Cliente Teste', '55999990009'));
      await db.atualizarCliente(meu, antes: atual);

      await db.excluirCliente(cliente);
      await expectLater(db.atualizarCliente(meu), barrado('não está mais no cadastro'));
    });
  });

  group('aparelho', () {
    test('a ficha nova entra com a OS, e o próximo conserto usa a mesma', () async {
      final primeira = await lerTudo(await abrir('Orçamento'));
      expect(primeira.nomeAparelho, 'Modelo X - Azul (128GB)');
      expect(primeira.cliente.nome, 'Cliente Teste');

      final ficha = AparelhosCompanion(id: Value(primeira.aparelho.id));
      final segunda = await lerTudo(await abrir('Orçamento', aparelho: ficha));
      expect(segunda.aparelho, primeira.aparelho);
      expect(await fichas(), hasLength(1));
    });

    test('se a OS não puder ser gravada, a ficha também não fica', () async {
      const semDados = OrdensServicoCompanion(tipoRegistro: Value('OS'));
      await expectLater(db.inserirOrdem(semDados, aparelho: novo()), throwsA(anything));
      expect(await fichas(), isEmpty);
    });

    test('modelo e cor da ficha não mudam; o IMEI que faltava entra uma vez', () async {
      final id = (await lerTudo(await abrir('Orçamento'))).aparelho.id;
      Future<void> deNovo(String imei) => abrir(
            'Orçamento',
            aparelho: novo(modelo: 'Outro', cor: 'Verde', imei: imei).copyWith(id: Value(id)),
          );

      await deNovo('000000000000001');
      await deNovo('000000000000001');
      await expectLater(deNovo('000000000000002'), barrado('já tem o IMEI 000000000000001'));
      final ficha = (await fichas()).single;
      expect(ficha.nome, 'Modelo X - Azul (128GB)');
      expect(ficha.imei, '000000000000001');
    });

    test('IMEI repetido é barrado no mesmo cliente e aceito em outro', () async {
      await abrir('Orçamento', aparelho: novo(imei: '000000000000001'));
      await expectLater(
        abrir('Orçamento', aparelho: novo(cor: 'Preto', imei: '000000000000001')),
        barrado('Este IMEI já é do Modelo X - Azul (128GB)'),
      );
      expect(await fichas(), hasLength(1));

      // Completar outra ficha com o mesmo IMEI também não pode.
      final semImei = (await lerTudo(await abrir('Orçamento', aparelho: novo(cor: 'Preto')))).aparelho;
      await expectLater(
        abrir('Orçamento', aparelho: semImei.toCompanion(true).copyWith(imei: const Value('000000000000001'))),
        barrado('Este IMEI já é do'),
      );

      final comprador = await db.inserirCliente(ClientesCompanion.insert(
          nome: 'Comprador', telefone: '55999990002', cpf: '22222222222'));
      await abrir('Orçamento', aparelho: novo(dono: comprador, imei: '000000000000001'));
      expect(await fichas(), hasLength(3));
    });

    test('maiúscula e espaço não criam outro modelo', () async {
      await abrir('Orçamento', aparelho: novo(modelo: ' iPhone  13 '));
      await abrir('Orçamento', aparelho: novo(modelo: 'iphone13', cor: 'Preto'));
      await abrir('Orçamento', aparelho: novo(modelo: 'IPHONE 13 PRO'));
      await abrir('Orçamento', aparelho: novo(modelo: 'galaxy A54'));

      expect(await db.listarModelos(), ['galaxy A54', 'iPhone 13', 'IPHONE 13 PRO']);
      final maisAtendido = (await db.obterVolumePorModelo()).first;
      expect((maisAtendido.modelo, maisAtendido.volume), ('iPhone 13', 2));
    });

    test('a ficha sai com a única OS dela, e fica se houver outra', () async {
      final primeira = await abrir('Orçamento');
      final ficha = AparelhosCompanion(id: Value((await lerTudo(primeira)).aparelho.id));
      final segunda = await abrir('Orçamento', aparelho: ficha);

      await db.excluirOrdem(primeira);
      expect(await fichas(), hasLength(1));
      await db.excluirOrdem(segunda);
      expect(await fichas(), isEmpty);

      // Quem ainda está com a ficha apagada na tela recebe um aviso claro.
      await expectLater(abrir('Orçamento', aparelho: ficha), barrado('não está mais no cadastro'));
    });
  });

  test('OS aberta no balcão já nasce com o valor combinado aprovado', () async {
    final id = await abrir('OS', centavos: 35000, servico: 'Troca de bateria');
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
      expect(ordem.valorCentavos, 90000);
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
      expect((await ler(id)).valorCentavos, 90000);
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
      expect(ordem.valorCentavos, 90000);
      expect(await respostas(id), isEmpty);
    });

    test('quem está com a tela antiga não muda o valor já aprovado', () async {
      final id = await orcamentoAprovado(90000);
      await expectLater(
        db.salvarProposta(id, servico: 'Tela', valorCentavos: 150000),
        barrado('já foi respondido'),
      );
      expect((await ler(id)).valorCentavos, 90000);
    });
  });

  group('recusar orçamento', () {
    test('não cobra, guarda o valor orçado e libera a retirada', () async {
      final id = await abrir('Orçamento');
      await db.recusarOrcamento(id, diagnostico: 'Placa', valorCentavos: 70000);

      expect((await ler(id)).valorCentavos, 0);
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
      expect(ordem.valorCentavos, 70000);
    });
  });

  group('valor durante o conserto', () {
    test('maior que o aprovado só passa com nova aprovação', () async {
      final id = await orcamentoAprovado(90000);
      Future<void> concluir() =>
          db.concluirReparo(id, servico: 'Tela e bateria', valorCentavos: 110000);

      await expectLater(concluir(), barrado('O cliente aprovou R\$ 900,00.'));
      expect((await ler(id)).status, 'Em Manutenção');
      expect((await ler(id)).valorCentavos, 90000);

      await db.aprovarNovoValor(id, servico: 'Tela e bateria', valorCentavos: 110000);
      await concluir();
      expect((await ler(id)).valorCentavos, 110000);
      expect(
        (await respostas(id)).map((r) => r.valorCentavos),
        [90000, 110000],
      );
    });

    test('desconto passa direto', () async {
      final id = await orcamentoAprovado(90000);
      await db.concluirReparo(id, servico: 'Tela', valorCentavos: 80000);
      expect((await ler(id)).valorCentavos, 80000);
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
      expect(await db.listarOrdensComCliente(), isEmpty);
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
