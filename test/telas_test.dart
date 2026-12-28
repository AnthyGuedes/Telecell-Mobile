import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/main.dart';

void main() {
  late AppDatabase db;
  late int cliente;

  // Cada teste usa bancos em memória separados, então o aviso não se aplica.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.comConexao(NativeDatabase.memory());
    AppDatabase.atual = db;
    cliente = await db.inserirCliente(ClientesCompanion.insert(
      nome: 'Cliente Teste',
      telefone: '55999990000',
      cpf: '00000000000',
    ));
  });

  tearDown(() => db.close());

  /// Abre o app em uma tela alta, para caber tudo sem rolar.
  Future<NavigatorState> abrirApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GestorOsApp());
    await tester.pumpAndSettle();
    return tester.state<NavigatorState>(find.byType(Navigator));
  }

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Future<void> digitar(WidgetTester tester, String campo, String texto) =>
      tester.enterText(find.widgetWithText(TextFormField, campo), texto);

  /// Grava uma OS, ou um orçamento sem valor, direto no banco.
  Future<int> gravar(String tipo, {int? centavos, String modelo = 'Modelo X'}) =>
      db.inserirOrdem(
        OrdensServicoCompanion(
          tipoRegistro: Value(tipo),
          dataEntrada: Value(DateTime(2026, 12, 27)),
          senhaDesbloqueio: const Value('1234'),
          deixouChip: const Value(true),
          problemaRelatado: const Value('Tela quebrada'),
          valorCentavos: Value(centavos),
          status: Value(tipo == 'OS' ? 'Em Manutenção' : 'Pendente'),
        ),
        aparelho: AparelhosCompanion.insert(
          clienteId: cliente,
          modelo: modelo,
          cor: 'Azul',
          armazenamento: '64GB',
        ),
      );

  group('cadastro', () {
    testWidgets('o tipo escolhido não volta sozinho', (tester) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed('/cadastro-os', arguments: 'OS');
      await tester.pumpAndSettle();
      expect(find.text('Abertura de OS'), findsOneWidget);

      await tocar(tester, find.text('Orçamento (OC)'));
      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Cliente Teste'));

      expect(find.text('Criar Orçamento'), findsOneWidget);
      expect(find.text('Registrar Orçamento'), findsOneWidget);
    });

    /// Preenche uma OS direta e toca em salvar.
    Future<void> salvarOs(WidgetTester tester, {required String valor}) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed('/cadastro-os', arguments: 'OS');
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Cliente Teste'));
      await digitar(tester, 'Peças a serem Trocadas / Serviço Contratado', 'Troca de tela');
      await digitar(tester, 'Valor Pré-Acordado (R\$)', valor);
      await digitar(tester, 'Modelo (ex: iPhone 13)', 'Modelo X');
      await digitar(tester, 'Cor (ex: Azul, Preto)', 'Azul');
      await digitar(tester, 'Senha Desbloqueio', '1234');
      await tester.enterText(find.byType(TextFormField).last, 'Tela quebrada');
      await tocar(tester, find.text('Cadastrar Entrada de Serviço'));
    }

    testWidgets('"1.250" é gravado como mil duzentos e cinquenta', (tester) async {
      await salvarOs(tester, valor: '1.250');
      final ordem = (await db.listarOrdensComCliente()).single.ordem;
      expect(ordem.valorCentavos, 125000);
      final aprovacao = await db.ultimaResposta(ordem.id, aprovado: true);
      expect(aprovacao!.valorCentavos, 125000);
    });

    testWidgets('"Puxar Dados" traz o aparelho inteiro e usa a mesma ficha', (tester) async {
      await gravar('OS', modelo: 'iPhone SE (2020)');
      final navegador = await abrirApp(tester);
      navegador.pushNamed('/cadastro-os', arguments: 'Orçamento');
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Cliente Teste'));
      await tocar(tester, find.text('Puxar Dados'));
      await tester.enterText(find.byType(TextFormField).last, 'Não carrega');
      await tocar(tester, find.text('Registrar Orçamento'));

      final nova = (await db.listarOrdensComCliente()).firstWhere((o) => o.ordem.tipoRegistro == 'Orçamento');
      expect(nova.nomeAparelho, 'iPhone SE (2020) - Azul (64GB)');
      expect(nova.ordem.senhaDesbloqueio, '1234');
      expect((nova.ordem.deixouChip, nova.ordem.deixouCapinha), (true, false));
      expect(nova.ordem.problemaRelatado, 'Não carrega');
      expect(await db.select(db.aparelhos).get(), hasLength(1));
    });

    testWidgets('valor que não dá para entender não é salvo', (tester) async {
      await salvarOs(tester, valor: '12,3,4');
      expect(find.textContaining('Valor inválido'), findsOneWidget);
      expect(await db.listarOrdensComCliente(), isEmpty);
    });
  });

  group('lista', () {
    testWidgets('lista, histórico e painel mostram aparelho, CPF e valor', (tester) async {
      await gravar('OS', centavos: 125000);
      void confere({int cpfs = 1}) {
        expect(find.text('Modelo X - Azul (64GB)'), findsOneWidget);
        expect(find.text('CPF: 000.000.000-00'), findsNWidgets(cpfs));
        expect(find.text('R\$ 1.250,00'), findsOneWidget);
      }

      final navegador = await abrirApp(tester);
      await tester.enterText(find.byType(TextField), 'azul');
      await tester.pumpAndSettle();
      confere();

      navegador.pushNamed('/lista-ordens', arguments: {'tabIndex': 0});
      await tester.pumpAndSettle();
      confere();

      tester.widget<TabBar>(find.byType(TabBar)).controller!.index = 1;
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Cliente Teste'));
      confere(cpfs: 2); // o histórico abre por cima da lista de clientes
      await tocar(tester, find.text('Modelo X - Azul (64GB)'));
      expect(find.text('Ficha Técnica do Celular'), findsOneWidget);
    });

    bool marcado(WidgetTester tester, String status) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, status))
        .selected;

    testWidgets('filtro e aba não voltam sozinhos depois de abrir outra tela', (tester) async {
      final navegador = await abrirApp(tester);
      Future<void> irEVoltar() async {
        navegador.pushNamed('/cadastro-os', arguments: 'OS');
        await tester.pumpAndSettle();
        navegador.pop();
        await tester.pumpAndSettle();
      }

      navegador.pushNamed('/lista-ordens', arguments: {'tabIndex': 0, 'statusFilter': 'Pendente'});
      await tester.pumpAndSettle();
      expect(marcado(tester, 'Pendente'), isTrue);

      await tocar(tester, find.widgetWithText(ChoiceChip, 'Concluído'));
      await irEVoltar();
      expect(marcado(tester, 'Concluído'), isTrue);
      expect(marcado(tester, 'Pendente'), isFalse);

      final abas = tester.widget<TabBar>(find.byType(TabBar)).controller!;
      abas.index = 1;
      await tester.pumpAndSettle();
      await irEVoltar();
      expect(abas.index, 1);
    });
  });

  group('tela da OS', () {
    Future<OrdemComCliente> ler(int id) async =>
        (await db.listarOrdensComCliente()).firstWhere((o) => o.ordem.id == id);

    /// Cria um orçamento pendente e abre a tela dele.
    Future<int> abrirOrcamento(WidgetTester tester) async {
      final id = await gravar('Orçamento');
      final navegador = await abrirApp(tester);
      navegador.pushNamed('/detalhes-os', arguments: await ler(id));
      await tester.pumpAndSettle();
      return id;
    }

    Future<void> aprovar(WidgetTester tester, {required String valor}) async {
      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Troca de tela');
      await digitar(tester, 'Valor do Orçamento (R\$)', valor);
      await tocar(tester, find.text('Aprovar e Iniciar'));
      await tocar(tester, find.text('Cliente aprovou'));
    }

    Future<void> pagar(WidgetTester tester, String forma, {String? valor}) async {
      await tocar(tester, find.text('Registrar Pagamento'));
      if (valor != null) await digitar(tester, 'Valor Recebido (R\$)', valor);
      await tocar(tester, find.widgetWithText(ChoiceChip, forma));
      await tocar(tester, find.text('Registrar'));
    }

    bool liberado(WidgetTester tester, String botao) => tester
        .widget<ButtonStyleButton>(find.ancestor(
          of: find.text(botao),
          matching: find.bySubtype<ButtonStyleButton>(),
        ))
        .enabled;

    testWidgets('do orçamento à entrega, com sinal e aumento aprovado', (tester) async {
      final id = await abrirOrcamento(tester);
      expect(find.text('OC #$id'), findsOneWidget);

      await aprovar(tester, valor: '1.250');
      expect(find.text('OS #$id'), findsOneWidget);
      expect((await ler(id)).ordem.status, 'Em Manutenção');
      expect((await ler(id)).ordem.valorCentavos, 125000);

      await pagar(tester, 'Pix', valor: '250');
      expect(find.text('R\$ 1.000,00'), findsOneWidget); // Falta

      // Cobrar mais do que o aprovado pergunta antes; "Voltar" não grava nada.
      await digitar(tester, 'Valor Final Cobrado (R\$)', '1.400,00');
      await tocar(tester, find.textContaining('Concluir Reparo'));
      expect(find.textContaining('Valor: R\$ 1.400,00\nAprovado antes: R\$ 1.250,00'), findsOneWidget);
      await tocar(tester, find.text('Voltar'));
      expect((await ler(id)).ordem.status, 'Em Manutenção');
      expect((await ler(id)).ordem.valorCentavos, 125000);

      await tocar(tester, find.textContaining('Concluir Reparo'));
      await tocar(tester, find.text('Cliente aprovou'));
      expect((await ler(id)).ordem.status, 'Aguardando Retirada');
      expect((await ler(id)).ordem.valorCentavos, 140000);

      expect(liberado(tester, 'Confirmar Entrega'), isFalse);
      expect(find.textContaining('Faltam R\$ 1.150,00'), findsOneWidget);
      await pagar(tester, 'Crédito'); // o campo já sugere o que falta
      expect(liberado(tester, 'Confirmar Entrega'), isTrue);
      await tocar(tester, find.text('Confirmar Entrega'));
      expect((await ler(id)).ordem.status, 'Concluído');

      // Entregue: os pagamentos aparecem, mas ninguém mexe neles.
      expect(find.textContaining('Crédito'), findsOneWidget);
      expect(find.byTooltip('Excluir pagamento'), findsNothing);
    });

    testWidgets('botão de status não pula a aprovação', (tester) async {
      final id = await abrirOrcamento(tester);
      await tocar(tester, find.widgetWithText(ChoiceChip, 'Em Manutenção'));
      expect((await ler(id)).ordem.status, 'Pendente');
      expect(find.text('Aprove ou recuse o orçamento para mudar o status.'), findsOneWidget);
    });

    testWidgets('recusado não é cobrado, mostra o orçado e pode ser reaberto', (tester) async {
      final id = await abrirOrcamento(tester);
      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Placa');
      await digitar(tester, 'Valor do Orçamento (R\$)', '700');
      await tocar(tester, find.text('Recusar'));

      expect((await ler(id)).ordem.valorCentavos, 0);
      expect(find.text('Valor Orçado (recusado):'), findsOneWidget);
      expect(find.text('R\$ 700,00'), findsOneWidget);
      expect(find.text('Pagamentos'), findsNothing);
      expect(liberado(tester, 'Confirmar Entrega'), isTrue);

      await tocar(tester, find.widgetWithText(ChoiceChip, 'Pendente'));
      expect((await ler(id)).ordem.status, 'Pendente');
      expect(find.widgetWithText(TextFormField, '700,00'), findsOneWidget);
    });

    testWidgets('pagamento exige forma, não passa do que falta e não apaga o que foi digitado', (tester) async {
      final id = await abrirOrcamento(tester);
      await aprovar(tester, valor: '900');
      await digitar(tester, 'Serviço Executado / Reparo Realizado', 'Tela e bateria');

      await tocar(tester, find.text('Registrar Pagamento'));
      await digitar(tester, 'Valor Recebido (R\$)', '900,01');
      await tocar(tester, find.text('Registrar'));
      expect(find.text('Faltam só R\$ 900,00.'), findsOneWidget);
      expect(find.text('Escolha a forma de pagamento'), findsOneWidget);
      await tocar(tester, find.text('Cancelar'));
      expect(await db.listarPagamentos(id), isEmpty);

      await pagar(tester, 'Dinheiro', valor: '100');
      expect(await db.listarPagamentos(id), hasLength(1));
      expect(find.widgetWithText(TextFormField, 'Tela e bateria'), findsOneWidget);

      // Com dinheiro recebido, a OS não pode ser apagada.
      await tocar(tester, find.byTooltip('Excluir serviço'));
      await tocar(tester, find.text('Excluir'));
      expect(find.textContaining('não pode ser apagada'), findsOneWidget);

      await tocar(tester, find.byTooltip('Excluir pagamento'));
      await tocar(tester, find.text('Excluir'));
      expect(await db.listarPagamentos(id), isEmpty);
    });
  });
}
