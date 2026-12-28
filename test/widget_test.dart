// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/main.dart';

void main() {
  testWidgets('Dashboard smoke test', (WidgetTester tester) async {
    final db = AppDatabase.comConexao(NativeDatabase.memory());
    AppDatabase.atual = db;
    addTearDown(db.close);

    // Build our app and trigger a frame.
    await tester.pumpWidget(const GestorOsApp());

    // Executa as microtarefas assíncronas iniciais
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify that our dashboard screen loaded successfully.
    expect(find.text('Telecell Mobile'), findsOneWidget);
  });
}
