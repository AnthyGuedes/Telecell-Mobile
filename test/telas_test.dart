import 'package:drift/drift.dart' show driftRuntimeOptions;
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
      final ordem = (await db.listarOrdensPorCliente(cliente)).single;
      expect(ordem.valor, 1250);
      final aprovacao = await db.ultimaResposta(ordem.id, aprovado: true);
      expect(aprovacao!.valorCentavos, 125000);
    });

    testWidgets('valor que não dá para entender não é salvo', (tester) async {
      await salvarOs(tester, valor: '12,3,4');
      expect(find.textContaining('Valor inválido'), findsOneWidget);
      expect(await db.listarOrdensPorCliente(cliente), isEmpty);
    });
  });

  group('lista', () {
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
}
