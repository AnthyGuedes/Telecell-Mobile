import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/dados/loja.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/main.dart';
import 'package:aoo_clientes/screens/enderecos.dart';
import 'package:aoo_clientes/servidor/servidor.dart';

import 'apoio.dart';

void main() {
  late AppDatabase db;
  late int cliente;
  late DateTime relogio;
  late Navegador pc; // o dono, no PC do servidor
  late Navegador aqui; // Ana, no aparelho em que o teste toca
  late Navegador outro; // Beto, em outro aparelho

  // Cada teste usa bancos em memória separados, então o aviso não se aplica.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.comConexao(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 28, 10);
    final servidor = Servidor(db, cofre: cofreRapido, agora: () => relogio);
    pc = Navegador(servidor, noPc: true);
    aqui = Navegador(servidor);
    outro = Navegador(servidor);
    await pc.fazer('criarDono', {'nome': 'Dono Teste', 'senha': senhaDeTeste});
    for (final nome in ['Ana', 'Beto']) {
      await pc.fazer('criarPerfil', {'nome': nome, 'senha': senhaDeTeste});
    }
    await aqui.entrar('Ana');
    await outro.entrar('Beto');
    Loja.atual = Loja.com(aqui);
    await Loja().conhecer();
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

  /// Texto fora das fontes do app faz o navegador buscar outra na internet.
  void conferirFonte(WidgetTester tester) {
    void visitar(RenderObject objeto) {
      if (objeto is RenderParagraph) {
        expect(objeto.text.style?.fontFamily, anyOf('Roboto', 'MaterialIcons'),
            reason: objeto.text.toPlainText());
      }
      objeto.visitChildren(visitar);
    }

    visitar(tester.renderObject(find.byType(MaterialApp)));
  }

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
    conferirFonte(tester);
  }

  /// Toca em um botão que confere senha. O cálculo dela faz pausas, e no teste
  /// o relógio só anda quando se manda.
  Future<void> tocarComSenha(WidgetTester tester, Finder alvo) async {
    await tocar(tester, alvo);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 1));
    }
    await tester.pumpAndSettle();
  }

  Future<void> digitar(WidgetTester tester, String campo, String texto) =>
      tester.enterText(find.widgetWithText(TextFormField, campo), texto);

  /// Grava uma OS, ou um orçamento sem valor, direto no banco.
  Future<int> gravar(
    String tipo, {
    int? centavos,
    String modelo = 'Modelo X',
    String? imei,
    String senha = '1234',
    int? ficha,
  }) =>
      db.inserirOrdem(
        OrdensServicoCompanion(
          tipoRegistro: Value(tipo),
          dataEntrada: Value(DateTime(2026, 12, 27)),
          senhaDesbloqueio: Value(senha),
          deixouChip: const Value(true),
          problemaRelatado: const Value('Tela quebrada'),
          valorCentavos: Value(centavos),
          status: Value(tipo == 'OS' ? 'Em Manutenção' : 'Pendente'),
        ),
        aparelho: ficha != null
            ? AparelhosCompanion(id: Value(ficha))
            : AparelhosCompanion.insert(
                clienteId: cliente,
                modelo: modelo,
                cor: 'Azul',
                armazenamento: '64GB',
                imei: Value(imei),
              ),
      );

  Future<OrdemComCliente> ler(int id) async =>
      (await db.listarOrdensComCliente()).firstWhere((o) => o.ordem.id == id);

  Future<List<Aparelho>> fichas() => db.select(db.aparelhos).get();

  group('cadastro', () {
    testWidgets('o tipo escolhido não volta sozinho', (tester) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.novaOs);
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
      navegador.pushNamed(Enderecos.novaOs);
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

    /// Abre um orçamento novo para o cliente de teste e escreve o problema.
    Future<void> orcar(WidgetTester tester) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.novoOrcamento);
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Cliente Teste'));
      await tester.enterText(find.byType(TextFormField).last, 'Não carrega');
    }

    Future<OrdemComCliente> ultima() async =>
        (await db.listarOrdensComCliente()).first;

    testWidgets('aparelho que já veio é escolhido na lista e mantém a ficha', (tester) async {
      final ficha = (await ler(await gravar('OS', modelo: 'iPhone SE (2020)', senha: 'antiga'))).aparelho.id;
      await gravar('OS', ficha: ficha);
      await gravar('OS', modelo: 'Galaxy A54', senha: '9999');
      await orcar(tester);

      // Cada aparelho aparece uma vez, e sem escolher não dá para salvar.
      expect(find.text('Galaxy A54 - Azul (64GB)'), findsOneWidget);
      expect(find.text('iPhone SE (2020) - Azul (64GB)'), findsOneWidget);
      expect(find.text('Ficha Técnica do Aparelho'), findsNothing);
      await tocar(tester, find.text('Registrar Orçamento'));
      expect(find.text('Escolha o aparelho ou toque em "Outro aparelho".'), findsOneWidget);
      expect(await db.listarOrdensComCliente(), hasLength(3));

      await tocar(tester, find.text('iPhone SE (2020) - Azul (64GB)'));
      expect(find.text('Modelo (ex: iPhone 13)'), findsNothing);
      await tocar(tester, find.text('Registrar Orçamento'));

      final nova = await ultima();
      expect(nova.aparelho.id, ficha);
      expect(nova.ordem.senhaDesbloqueio, '1234'); // a da última vez
      expect((nova.ordem.deixouChip, nova.ordem.deixouCapinha), (true, false));
      expect(nova.ordem.problemaRelatado, 'Não carrega');
      expect(await fichas(), hasLength(2));
    });

    testWidgets('"Outro aparelho" não leva a senha do que tinha sido escolhido', (tester) async {
      await gravar('OS');
      await orcar(tester);
      await tocar(tester, find.text('Modelo X - Azul (64GB)'));
      // A senha antiga não aparece: só o aviso de que ela será repetida.
      expect(find.text('Vazio: usa a senha da última vez'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '1234'), findsNothing);

      await tocar(tester, find.text('Outro aparelho'));
      expect(find.text('Vazio: usa a senha da última vez'), findsNothing);
      await digitar(tester, 'Modelo (ex: iPhone 13)', 'Modelo Y');
      await digitar(tester, 'Cor (ex: Azul, Preto)', 'Preto');
      await digitar(tester, 'Senha Desbloqueio', '5678');
      await tocar(tester, find.text('Registrar Orçamento'));

      final nova = await ultima();
      expect(nova.nomeAparelho, 'Modelo Y - Preto (128GB)');
      expect(nova.ordem.senhaDesbloqueio, '5678');
      expect(nova.ordem.deixouChip, isFalse);
      expect(await fichas(), hasLength(2));
    });

    testWidgets('IMEI é opcional, precisa de 15 números e completa a ficha', (tester) async {
      await gravar('OS');
      await orcar(tester);
      await tocar(tester, find.text('Modelo X - Azul (64GB)'));
      await digitar(tester, 'IMEI (opcional)', '123');
      await tocar(tester, find.text('Registrar Orçamento'));
      expect(find.text('O IMEI tem 15 números'), findsOneWidget);

      await digitar(tester, 'IMEI (opcional)', '00-000000-000000-1');
      await tocar(tester, find.text('Registrar Orçamento'));
      expect((await fichas()).single.imei, '000000000000001');
      expect(await db.listarOrdensComCliente(), hasLength(2));
    });

    testWidgets('modelo já usado vira sugestão, e só entra se for tocado', (tester) async {
      await gravar('OS', modelo: 'iPhone 13 Pro');
      await orcar(tester);
      await tocar(tester, find.text('Outro aparelho'));
      await digitar(tester, 'Modelo (ex: iPhone 13)', 'iphone13');
      await tester.pumpAndSettle();
      expect(find.text('iPhone 13 Pro'), findsOneWidget);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'iphone13'), findsOneWidget);

      await digitar(tester, 'Modelo (ex: iPhone 13)', 'IPHONE');
      await tester.pumpAndSettle();
      await tocar(tester, find.text('iPhone 13 Pro'));
      await digitar(tester, 'Cor (ex: Azul, Preto)', 'Preto');
      await digitar(tester, 'Senha Desbloqueio', '5678');
      await tocar(tester, find.text('Registrar Orçamento'));
      expect((await ultima()).nomeAparelho, 'iPhone 13 Pro - Preto (128GB)');
    });

    testWidgets('CPF repetido mostra de quem é e usa o cadastro que existe', (tester) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.novaOs);
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Criar Novo'));
      await digitar(tester, 'Nome Completo', 'Outro Nome');
      await digitar(tester, 'Telefone', '55999990001');
      await digitar(tester, 'CPF', '000.000.000-00');
      await tocar(tester, find.text('Salvar e Selecionar'));
      expect(find.textContaining('é de Cliente Teste, telefone 55999990000'), findsOneWidget);

      // "Corrigir CPF" volta sem perder o que foi digitado.
      await tocar(tester, find.text('Corrigir CPF'));
      expect(find.widgetWithText(TextFormField, 'Outro Nome'), findsOneWidget);

      await tocar(tester, find.text('Salvar e Selecionar'));
      await tocar(tester, find.text('Abrir Cadastro'));
      expect(find.text('Vincular Cliente'), findsNothing);
      expect(find.text('Cliente Teste'), findsOneWidget);
      expect((await db.listarClientes()).single.telefone, '55999990000');
    });

    testWidgets('tocar duas vezes em cadastrar cria uma OS só', (tester) async {
      await orcar(tester);
      await digitar(tester, 'Modelo (ex: iPhone 13)', 'Modelo X');
      await digitar(tester, 'Cor (ex: Azul, Preto)', 'Azul');
      await digitar(tester, 'Senha Desbloqueio', '1234');
      final botao = find.text('Registrar Orçamento');
      await tester.ensureVisible(botao);
      await tester.tap(botao);
      await tester.tap(botao);
      await tester.pumpAndSettle();
      expect(await db.listarOrdensComCliente(), hasLength(1));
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

      navegador.pushNamed(Enderecos.ordens);
      await tester.pumpAndSettle();
      confere();

      tester.widget<TabBar>(find.byType(TabBar)).controller!.index = 1;
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Cliente Teste'));
      confere(cpfs: 2); // o histórico abre por cima da lista de clientes
      await tocar(tester, find.text('Modelo X - Azul (64GB)'));
      expect(find.text('Ficha Técnica do Celular'), findsOneWidget);
    });

    testWidgets('toda busca acha o CPF com ou sem pontuação', (tester) async {
      await gravar('OS');
      final navegador = await abrirApp(tester);
      Future<void> procurar() async {
        for (final (busca, achado) in [('000.000', 1), ('000000', 1), ('777', 0)]) {
          await tester.enterText(find.byType(TextField).last, busca);
          await tester.pumpAndSettle();
          expect(find.text('Cliente Teste'), findsNWidgets(achado), reason: busca);
        }
      }

      await procurar(); // painel
      navegador.pushNamed(Enderecos.ordens);
      await tester.pumpAndSettle();
      await procurar();
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index = 1;
      await tester.pumpAndSettle();
      await procurar();
      navegador.pushNamed(Enderecos.novaOs);
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Selecionar Cliente...'));
      await procurar();
    });

    testWidgets('CPF repetido abre o histórico, e a edição não aceita o de outro', (tester) async {
      await db.inserirCliente(ClientesCompanion.insert(
          nome: 'Outra Pessoa', telefone: '55999990001', cpf: '11111111111'));
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.clientes);
      await tester.pumpAndSettle();

      await tocar(tester, find.byType(FloatingActionButton));
      await digitar(tester, 'Nome Completo', '   ');
      await digitar(tester, 'Telefone', '55999990002');
      await digitar(tester, 'CPF', '00000000000');
      await tocar(tester, find.text('Salvar'));
      expect(find.text('Nome é obrigatório'), findsOneWidget);
      await digitar(tester, 'Nome Completo', 'Mais Alguém');
      await tocar(tester, find.text('Salvar'));
      await tocar(tester, find.text('Abrir Cadastro'));
      expect(find.text('CPF: 000.000.000-00 • Tel: 55999990000'), findsOneWidget);
      expect(find.text('Nenhum serviço registrado para este cliente.'), findsOneWidget);
      navegador.pop();
      await tester.pumpAndSettle();

      await tocar(tester, find.byTooltip('Editar dados').last); // Outra Pessoa
      await digitar(tester, 'CPF', '000.000.000-00');
      await tocar(tester, find.text('Salvar'));
      expect(find.widgetWithText(AlertDialog, 'Este CPF já é de Cliente Teste.'), findsOneWidget);
      expect((await db.listarClientes()).map((c) => c.cpf), ['00000000000', '11111111111']);
    });

    bool marcado(WidgetTester tester, String status) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, status))
        .selected;

    testWidgets('filtro e aba não voltam sozinhos depois de abrir outra tela', (tester) async {
      final navegador = await abrirApp(tester);
      Future<void> irEVoltar() async {
        navegador.pushNamed(Enderecos.novaOs);
        await tester.pumpAndSettle();
        navegador.pop();
        await tester.pumpAndSettle();
      }

      navegador.pushNamed(Enderecos.ordensCom('Pendente'));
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
    /// Cria um orçamento pendente e abre a tela dele.
    Future<int> abrirOrcamento(WidgetTester tester) async {
      final id = await gravar('Orçamento');
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.os(id));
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

      // Entregue: os pagamentos aparecem, mas ninguém mexe neles. O segundo
      // texto é o de quem recebeu.
      expect(find.textContaining('Crédito'), findsNWidgets(2));
      expect(find.byTooltip('Excluir pagamento'), findsNothing);
    });

    testWidgets('mostra o IMEI e os outros consertos do mesmo aparelho', (tester) async {
      final antiga = await gravar('OS', centavos: 0, imei: '000000000000001');
      final ficha = (await ler(antiga)).aparelho.id;
      final nova = await gravar('Orçamento', ficha: ficha);
      await gravar('OS', modelo: 'Modelo Y');
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.os(nova));
      await tester.pumpAndSettle();

      expect(find.text('000000000000001'), findsOneWidget);
      expect(find.text('Outros Consertos deste Aparelho'), findsOneWidget);
      expect(find.textContaining('• 27/12/2026 •'), findsOneWidget);
      await tocar(tester, find.text('#$antiga • 27/12/2026 • Em Manutenção'));
      expect(find.text('OS #$antiga'), findsOneWidget);

      // Apagar a de baixo pela lista fecha também a tela dela.
      await tocar(tester, find.textContaining('#$nova •'));
      await tocar(tester, find.byTooltip('Excluir serviço'));
      await tocar(tester, find.text('Excluir'));
      expect(find.text('OS #$antiga'), findsOneWidget);
      expect(find.text('Outros Consertos deste Aparelho'), findsNothing);
      navegador.pop();
      await tester.pumpAndSettle();
      expect(find.text('Ficha Técnica do Celular'), findsNothing);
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

    testWidgets('OS aberta em outro aparelho: dá para ver, não para mudar', (tester) async {
      final id = await gravar('Orçamento');
      final delas = await outro.fazer('travar', {'ordemId': id});
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.os(id));
      await tester.pumpAndSettle();
      expect(find.text('Beto está com esta OS aberta. Você pode ver, mas não mudar.'), findsOneWidget);
      expect(find.text('Liberar para Mim'), findsNothing); // só o dono
      expect(find.text('Salvar'), findsNothing);
      await tester.tap(find.text('Recusar'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.textContaining('informe o diagnóstico'), findsNothing);

      await outro.fazer('soltarTrava', {'ordemId': id, 'trava': delas['trava']});
      await tocar(tester, find.text('Tentar de Novo'));
      expect(find.textContaining('está com esta OS aberta'), findsNothing);
      await aprovar(tester, valor: '100');
      expect((await ler(id)).ordem.status, 'Em Manutenção');

      // Fechar a tela solta a OS na hora.
      expect((await outro.fazer('travar', {'ordemId': id}))['ocupadaPor'], 'Ana');
      navegador.pop();
      await tester.pumpAndSettle();
      expect((await outro.fazer('travar', {'ordemId': id}))['ocupadaPor'], isNull);
    });

    testWidgets('aparelho que dormiu mostra o que o outro mudou', (tester) async {
      final id = await abrirOrcamento(tester);
      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Digitado aqui');

      // Com a tela aberta, o sinal mantém a trava.
      relogio = relogio.add(const Duration(seconds: 50));
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      relogio = relogio.add(const Duration(seconds: 50));
      expect((await outro.fazer('travar', {'ordemId': id}))['ocupadaPor'], 'Ana');

      // Dormiu: o outro muda a OS e solta.
      relogio = relogio.add(const Duration(seconds: 50));
      final trava = {'ordemId': id, 'trava': (await outro.fazer('travar', {'ordemId': id}))['trava']};
      await outro.fazer('salvarProposta', {...trava, 'servico': 'Do Beto', 'valor': 5000});
      await outro.fazer('soltarTrava', trava);

      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(find.textContaining('Esta OS mudou em outro aparelho'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Do Beto'), findsOneWidget);
      await aprovar(tester, valor: '60');
      expect((await ler(id)).ordem.valorCentavos, 6000);
    });

    testWidgets('gravar com a tela antiga é recusado e mostra os dados atuais', (tester) async {
      final id = await abrirOrcamento(tester);
      relogio = relogio.add(const Duration(seconds: 61));
      final trava = {'ordemId': id, 'trava': (await outro.fazer('travar', {'ordemId': id}))['trava']};
      await outro.fazer('aprovarOrcamento', {...trava, 'servico': 'Do Beto', 'valor': 5000});

      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Daqui');
      await tocar(tester, find.text('Recusar'));
      expect(find.text('Beto está com esta OS aberta. Nada foi gravado.'), findsOneWidget);
      expect((await ler(id)).ordem.status, 'Em Manutenção');
      expect(find.text('OS #$id'), findsOneWidget);
    });

    testWidgets('a senha só aparece ao tocar, e fica anotado quem viu', (tester) async {
      final id = await gravar('OS', centavos: 0, senha: '0,1,2,5');
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.os(id));
      await tester.pumpAndSettle();
      expect(find.text('0,1,2,5'), findsNothing);
      expect(find.text('Padrão Visual:'), findsNothing);

      await tocar(tester, find.text('Ver Senha'));
      expect(find.text('0,1,2,5'), findsOneWidget);
      expect(find.text('Padrão Visual:'), findsOneWidget);
      expect(find.text('Viu a senha do aparelho'), findsOneWidget);
      expect(find.text('Ana • 28/12/2026 às 10:00'), findsOneWidget);
      await tocar(tester, find.text('Esconder'));
      expect(find.text('0,1,2,5'), findsNothing);
    });
  });

  group('endereço', () {
    /// Abre a página em um endereço, como depois de atualizar.
    Future<void> atualizarEm(WidgetTester tester, String endereco) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Loja.atual = Loja.com(aqui);
      await tester.pumpWidget(GestorOsApp(endereco: endereco));
      await Loja().conhecer();
      await tester.pumpAndSettle();
    }

    testWidgets('atualizar a página volta para a mesma OS, com a trava', (tester) async {
      await gravar('OS', centavos: 0);
      final id = await gravar('Orçamento', modelo: 'Modelo Y');
      await aqui.fazer('travar', {'ordemId': id}); // a de antes de atualizar
      await atualizarEm(tester, Enderecos.os(id));
      expect(find.text('OC #$id'), findsOneWidget);
      expect(find.text('Modelo Y - Azul (64GB)'), findsOneWidget);
      expect(find.textContaining('Você pode ver, mas não mudar'), findsNothing);

      // Voltar cai no painel, e não em uma página vazia.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Olá, Ana!'), findsOneWidget);
    });

    testWidgets('o filtro da lista também fica no endereço', (tester) async {
      await gravar('OS', centavos: 0);
      await gravar('Orçamento', modelo: 'Modelo Y');
      await atualizarEm(tester, Enderecos.ordensCom('Em Manutenção'));
      expect(find.text('Modelo X - Azul (64GB)'), findsOneWidget);
      expect(find.text('Modelo Y - Azul (64GB)'), findsNothing);
    });

    testWidgets('OS apagada avisa e volta para o painel', (tester) async {
      await atualizarEm(tester, Enderecos.os(99));
      expect(find.textContaining('#99 não existe mais'), findsOneWidget);
      expect(find.text('Olá, Ana!'), findsOneWidget);
    });

    testWidgets('só o dono abre a equipe pelo endereço, e quem entra depois começa no painel', (tester) async {
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.equipe);
      await tester.pumpAndSettle();
      expect(find.text('Equipe e Cópia de Segurança'), findsNothing);
      expect(find.text('Olá, Ana!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      await atualizarEm(tester, Enderecos.estoque);
      expect(find.text('Inteligência de Estoque'), findsOneWidget);
      await Loja().sair();
      await tester.pumpAndSettle();
      await digitar(tester, 'Nome', 'Ana');
      await digitar(tester, 'Senha', senhaDeTeste);
      await tocarComSenha(tester, find.text('Entrar'));
      expect(find.text('Olá, Ana!'), findsOneWidget);
    });
  });

  group('computador', () {
    final windows = TargetPlatformVariant.only(TargetPlatform.windows);

    /// Abre o app do tamanho de um notebook.
    Future<NavigatorState> abrirNoNotebook(WidgetTester tester) async {
      final navegador = await abrirApp(tester);
      tester.view.physicalSize = const Size(1366, 768);
      await tester.pumpAndSettle();
      return navegador;
    }

    testWidgets('o painel cabe na tela e o menu leva a tudo', (tester) async {
      await gravar('OS', centavos: 0);
      final id = await gravar('Orçamento', modelo: 'Modelo Y');
      await abrirNoNotebook(tester);
      for (final texto in ['Total Geral', 'Pendentes', 'Em Manutenção', 'Aguardando Retirada',
          'Concluídos', 'Últimas Ordens', '#$id  Modelo Y - Azul (64GB)']) {
        final onde = tester.getRect(find.text(texto).first);
        expect(onde.bottom, lessThan(768), reason: texto);
        expect(onde.left, greaterThan(216), reason: texto);
      }
      expect(find.text('Ações Rápidas'), findsNothing);
      expect(find.text('Equipe e Cópia'), findsNothing); // só o dono

      await tocar(tester, find.text('Clientes'));
      expect(find.text('Cliente Teste'), findsOneWidget);
      await tocar(tester, find.text('Estoque'));
      expect(find.text('Inteligência de Estoque'), findsOneWidget);
      await tocar(tester, find.text('Painel'));
      expect(find.text('Olá, Ana!'), findsOneWidget);
      await tocar(tester, find.byTooltip('Meu perfil'));
      await tocar(tester, find.text('Sair deste aparelho'));
      expect(find.text('Entrar'), findsOneWidget);
    }, variant: windows);

    /// Quem está com a OS, visto pelo Beto. Se estava livre, ele a solta de novo.
    Future<String?> comQuem(int id) async {
      final trava = await outro.fazer('travar', {'ordemId': id});
      if (trava['trava'] != null) {
        await outro.fazer('soltarTrava', {'ordemId': id, 'trava': trava['trava']});
      }
      return trava['ocupadaPor'];
    }

    testWidgets('a OS abre ao lado da lista, e só a clicada fica travada', (tester) async {
      final x = await gravar('OS', centavos: 0);
      final y = await gravar('OS', centavos: 0, modelo: 'Modelo Y');
      await abrirNoNotebook(tester);
      await tocar(tester, find.text('Ordens'));
      expect(find.text('Clique em uma ordem para abrir aqui.'), findsOneWidget);
      expect((await comQuem(x), await comQuem(y)), (null, null));

      await tocar(tester, find.text('#$x  Modelo X - Azul (64GB)'));
      expect(find.text('OS #$x'), findsOneWidget);
      expect((await comQuem(x), await comQuem(y)), ('Ana', null));

      await tocar(tester, find.text('#$y  Modelo Y - Azul (64GB)')); // a lista continua ali
      expect(find.text('OS #$x'), findsNothing);
      expect(find.text('OS #$y'), findsOneWidget);
      expect((await comQuem(x), await comQuem(y)), (null, 'Ana'));

      await tocar(tester, find.byTooltip('Fechar a OS'));
      expect(await comQuem(y), isNull);

      // Apagada, a OS some dos dois lados.
      await tocar(tester, find.text('#$y  Modelo Y - Azul (64GB)'));
      await tocar(tester, find.byTooltip('Excluir serviço'));
      await tocar(tester, find.text('Excluir'));
      expect(find.text('OS #$y'), findsNothing);
      expect(find.text('#$y  Modelo Y - Azul (64GB)'), findsNothing);
      expect(find.text('#$x  Modelo X - Azul (64GB)'), findsOneWidget);
    }, variant: windows);

    testWidgets('o que foi digitado e não salvo só se perde se a pessoa quiser', (tester) async {
      final x = await gravar('Orçamento');
      final y = await gravar('OS', centavos: 0, modelo: 'Modelo Y');
      final navegador = await abrirNoNotebook(tester);
      await tocar(tester, find.text('#$x  Modelo X - Azul (64GB)'));
      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Troca de tela');

      for (final alvo in [
        find.text('#$y  Modelo Y - Azul (64GB)'),
        find.text('Painel'),
        find.byTooltip('Fechar a OS'),
      ]) {
        await tocar(tester, alvo);
        expect(find.text('Descartar o que foi digitado?'), findsOneWidget);
        await tocar(tester, find.text('Continuar Aqui'));
        expect(find.widgetWithText(TextFormField, 'Troca de tela'), findsOneWidget);
      }
      await navegador.maybePop(); // o botão de voltar do navegador
      await tester.pumpAndSettle();
      await tocar(tester, find.text('Continuar Aqui'));

      // Encolher a janela mostra só a OS, com o texto e a trava.
      tester.view.physicalSize = const Size(700, 768);
      await tester.pumpAndSettle();
      expect(find.text('Painel'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Troca de tela'), findsOneWidget);
      expect(await comQuem(x), 'Ana');
      tester.view.physicalSize = const Size(1366, 768);
      await tester.pumpAndSettle();

      // Salvo, não pergunta mais, e a lista já mostra o valor novo.
      await digitar(tester, 'Valor do Orçamento (R\$)', '150');
      await tocar(tester, find.text('Registrar / Salvar Proposta'));
      expect((await ler(x)).ordem.valorCentavos, 15000);
      expect(find.text('R\$ 150,00'), findsWidgets);
      await digitar(tester, 'Diagnóstico Técnico / Serviço Proposto', 'Outro texto');
      await tocar(tester, find.text('#$y  Modelo Y - Azul (64GB)'));
      await tocar(tester, find.text('Descartar'));
      expect(find.text('OS #$y'), findsOneWidget);
      await tocar(tester, find.text('Painel'));
      expect(find.text('Olá, Ana!'), findsOneWidget);
      expect((await ler(x)).ordem.servicoExecutado, 'Troca de tela');
      expect((await comQuem(x), await comQuem(y)), (null, null));
    }, variant: windows);

    testWidgets('outro conserto e histórico do cliente também abrem ao lado', (tester) async {
      final antiga = await gravar('OS', centavos: 0);
      final nova = await gravar('OS', centavos: 0, ficha: (await ler(antiga)).aparelho.id);
      final navegador = await abrirNoNotebook(tester);
      navegador.pushNamed(Enderecos.os(nova)); // como depois de atualizar a página
      await tester.pumpAndSettle();
      expect(find.text('Ordens'), findsNWidgets(2)); // no menu e na lista
      await tocar(tester, find.text('#$antiga • 27/12/2026 • Em Manutenção'));
      expect(find.text('OS #$antiga'), findsOneWidget);
      expect((await comQuem(antiga), await comQuem(nova)), ('Ana', null));

      await tocar(tester, find.text('Clientes'));
      await tocar(tester, find.text('Cliente Teste'));
      await tocar(tester, find.text('Modelo X - Azul (64GB)').first);
      expect(find.textContaining('OS #'), findsOneWidget);
      expect(find.text('Ficha do Cliente'), findsOneWidget);
    }, variant: windows);

    testWidgets('Nova OS em duas colunas grava e volta para o painel', (tester) async {
      await abrirNoNotebook(tester);
      await tocar(tester, find.text('Nova OS'));
      expect(tester.getTopLeft(find.text('Checklist Física e Acessórios')).dy,
          tester.getTopLeft(find.text('Identificação do Cliente')).dy);

      await tocar(tester, find.text('Selecionar Cliente...'));
      await tocar(tester, find.text('Cliente Teste'));
      await digitar(tester, 'Modelo (ex: iPhone 13)', 'Modelo Z');
      await digitar(tester, 'Cor (ex: Azul, Preto)', 'Azul');
      await tocar(tester, find.text('Ordens'));
      await tocar(tester, find.text('Continuar Aqui'));

      // Mudar o tamanho da janela não apaga nada.
      tester.view.physicalSize = const Size(700, 768);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(1366, 768);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'Modelo Z'), findsOneWidget);

      await digitar(tester, 'Senha Desbloqueio', '1234');
      await digitar(tester, 'Peças a serem Trocadas / Serviço Contratado', 'Troca de tela');
      await digitar(tester, 'Valor Pré-Acordado (R\$)', '300');
      await tester.enterText(find.byType(TextFormField).last, 'Tela quebrada');
      await tocar(tester, find.text('Cadastrar Entrada de Serviço'));
      expect(find.text('Descartar o que foi digitado?'), findsNothing);
      expect(find.text('Últimas Ordens'), findsOneWidget);
      expect(find.textContaining('Modelo Z - Azul (128GB)'), findsOneWidget);
    }, variant: windows);

    testWidgets('janela estreita usa o visual do celular', (tester) async {
      await abrirNoNotebook(tester);
      tester.view.physicalSize = const Size(700, 768);
      await tester.pumpAndSettle();
      expect(find.text('Ações Rápidas'), findsOneWidget);
      expect(find.text('Novo Orçamento'), findsOneWidget);
      expect(find.text('Estoque'), findsNothing);
    }, variant: windows);

    testWidgets('tablet deitado continua com o visual de antes', (tester) async {
      await abrirNoNotebook(tester);
      expect(find.text('Ações Rápidas'), findsOneWidget);
      expect(find.text('Últimas Ordens'), findsNothing);
      expect(find.text('Estoque'), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
  });

  group('entrada', () {
    testWidgets('acesso encerrado fecha as telas e pede para entrar', (tester) async {
      await gravar('OS', centavos: 0);
      final navegador = await abrirApp(tester);
      navegador.pushNamed(Enderecos.ordens);
      await tester.pumpAndSettle();
      expect(find.text('Modelo X - Azul (64GB)'), findsOneWidget);

      await pc.fazer('encerrarAcesso', {'perfilId': Loja().perfil!.id});
      await tester.pump(const Duration(seconds: 15)); // a lista se atualiza sozinha
      await tester.pumpAndSettle();
      expect(find.text('Modelo X - Azul (64GB)'), findsNothing);
      expect(find.textContaining('foi encerrado'), findsOneWidget);

      await digitar(tester, 'Nome', 'ana');
      await digitar(tester, 'Senha', 'senha-errada');
      await tocarComSenha(tester, find.text('Entrar'));
      expect(find.text('Nome ou senha errados.'), findsOneWidget);
      await digitar(tester, 'Senha', senhaDeTeste);
      await tocarComSenha(tester, find.text('Entrar'));
      expect(find.text('Olá, Ana!'), findsOneWidget);
      expect(find.text('Analista de Dados'), findsNothing);

      await tocar(tester, find.byTooltip('Meu perfil'));
      expect(find.text('Equipe e cópia de segurança'), findsNothing); // só o dono
      await tocar(tester, find.text('Sair deste aparelho'));
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('o dono cria perfil, solta um preso e vê o que foi apagado', (tester) async {
      Loja.atual = Loja.com(pc);
      await Loja().conhecer();
      await abrirApp(tester);
      await tocar(tester, find.byTooltip('Meu perfil'));
      await tocar(tester, find.text('Equipe e cópia de segurança'));
      expect(find.textContaining('Aberto em Celular Android (Chrome)'), findsNWidgets(3));

      await tocar(tester, find.text('Novo Perfil'));
      await digitar(tester, 'Nome', 'Ana');
      await digitar(tester, 'Senha nova', senhaDeTeste);
      await digitar(tester, 'Repita a senha nova', 'diferente');
      await tocar(tester, find.text('Criar'));
      expect(find.text('As senhas não são iguais'), findsOneWidget);
      await digitar(tester, 'Repita a senha nova', senhaDeTeste);
      await tocarComSenha(tester, find.text('Criar'));
      expect(find.text('Já existe o perfil Ana.'), findsOneWidget);
      await digitar(tester, 'Nome', 'Caio');
      await tocarComSenha(tester, find.text('Criar'));
      expect(find.text('Caio'), findsOneWidget);

      await tocar(tester, find.byTooltip('Opções de Ana'));
      await tocar(tester, find.text('Encerrar acesso'));
      await tocar(tester, find.text('Encerrar'));
      expect((await aqui.pedir('listarClientes')).$1, 401);
      expect(find.text('Encerrou o acesso de Ana'), findsOneWidget);
    });

    testWidgets('sem servidor, avisa e deixa tentar de novo', (tester) async {
      aqui.semRede = true;
      // Como no app: a tela já está aberta quando a resposta chega.
      Loja.atual = Loja.com(aqui);
      await tester.pumpWidget(const GestorOsApp());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await Loja().conhecer();
      await tester.pumpAndSettle();
      expect(find.textContaining('Não achei o servidor da loja'), findsOneWidget);
      aqui.semRede = false;
      await tocar(tester, find.text('Tentar de Novo'));
      expect(find.text('Olá, Ana!'), findsOneWidget);
    });
  });
}
