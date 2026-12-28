import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dados/loja.dart';
import 'screens/enderecos.dart';
import 'screens/entrar_page.dart';

void main() {
  // O Flutter esquece o endereço da página assim que a tela de entrada abre,
  // então ele é guardado antes, para voltar ao mesmo lugar depois dela.
  final endereco = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.defaultRouteName;
  Loja.atual = Loja.com(http.Client());
  Loja().conhecer();
  runApp(GestorOsApp(endereco: endereco));
}

class GestorOsApp extends StatefulWidget {
  /// Onde a página estava quando foi aberta ou atualizada.
  final String endereco;

  const GestorOsApp({super.key, this.endereco = Enderecos.painel});

  @override
  State<GestorOsApp> createState() => _GestorOsAppState();
}

class _GestorOsAppState extends State<GestorOsApp> {
  late String _endereco = widget.endereco;
  int? _perfilId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Loja(),
        builder: (context, _) {
          final perfil = Loja().perfil;
          // Depois que alguém sai, o próximo começa pelo painel
          if (_perfilId != null && perfil?.id != _perfilId) _endereco = Enderecos.painel;
          _perfilId = perfil?.id;
          return _buildApp(perfil);
        },
      );

  // A chave é o perfil: quando ele muda ou sai, as telas abertas se fecham.
  Widget _buildApp(PerfilAtual? perfil) {
    return MaterialApp(
      key: ValueKey(perfil?.id),
      title: 'Gestor OS - Telecell Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          primary: const Color(0xFF1565C0),
          secondary: const Color(0xFFE67E22),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color.fromARGB(255, 214, 217, 221),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        // Design dos inputs globalmente unificado para estilo premium
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          labelStyle: TextStyle(color: Colors.grey[700], fontSize: 13),
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        ),
      ),
      // Sem perfil, qualquer endereço cai na tela de entrada
      onGenerateInitialRoutes: perfil != null
          ? null
          : (_) => [MaterialPageRoute<void>(builder: (_) => const EntrarPage())],
      initialRoute: _endereco,
      onGenerateRoute: abrirEndereco,
      onUnknownRoute: (_) => abrirEndereco(const RouteSettings(name: Enderecos.painel)),
    );
  }
}
