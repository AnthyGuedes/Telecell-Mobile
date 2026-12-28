// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aoo_clientes/dados/loja.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/main.dart';
import 'package:aoo_clientes/servidor/servidor.dart';

import 'apoio.dart';

void main() {
  testWidgets('primeiro acesso: o dono nasce no PC e cai no painel', (tester) async {
    final db = AppDatabase.comConexao(NativeDatabase.memory());
    addTearDown(db.close);
    final servidor = Servidor(db, cofre: cofreRapido);

    // Em outro aparelho, a tela só explica onde criar.
    Loja.atual = Loja.com(Navegador(servidor));
    await Loja().conhecer();
    await tester.pumpWidget(const GestorOsApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('só pode ser criado no PC do servidor'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    await tester.pumpWidget(const SizedBox());

    Loja.atual = Loja.com(Navegador(servidor, noPc: true));
    await Loja().conhecer();
    await tester.pumpWidget(const GestorOsApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Dono Teste');
    await tester.enterText(find.widgetWithText(TextFormField, 'Senha'), 'curta');
    await tester.enterText(find.widgetWithText(TextFormField, 'Repita a senha'), senhaDeTeste);
    await tester.tap(find.text('Criar Perfil do Dono'));
    await tester.pumpAndSettle();
    expect(find.text('Use pelo menos 8 caracteres'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Senha'), senhaDeTeste);
    await tester.tap(find.text('Criar Perfil do Dono'));
    // O cálculo da senha faz pausas, e no teste o relógio só anda assim.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text('Telecell Mobile'), findsOneWidget);
    expect(find.text('Olá, Dono Teste!'), findsOneWidget);
  });
}
