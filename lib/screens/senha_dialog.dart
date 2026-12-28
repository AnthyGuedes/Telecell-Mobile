import 'package:flutter/material.dart';
import '../regras/atendimento.dart';
import 'entrar_page.dart';

/// Pede uma senha nova, com repetição. Com [pedirNome] ou [pedirAtual], pede
/// também o nome do perfil ou a senha de hoje. Só fecha quando dá certo.
class SenhaDialog extends StatefulWidget {
  final String titulo;
  final String botao;
  final bool pedirNome;
  final bool pedirAtual;
  final Future<void> Function({required String nome, required String atual, required String nova}) aoSalvar;

  const SenhaDialog({
    super.key,
    required this.titulo,
    required this.botao,
    this.pedirNome = false,
    this.pedirAtual = false,
    required this.aoSalvar,
  });

  @override
  State<SenhaDialog> createState() => _SenhaDialogState();
}

class _SenhaDialogState extends State<SenhaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _repetir = TextEditingController();
  bool _ocupado = false;
  String? _erro;

  @override
  void dispose() {
    for (final c in [_nome, _atual, _nova, _repetir]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_ocupado || !_formKey.currentState!.validate()) return;
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await widget.aoSalvar(nome: _nome.text, atual: _atual.text, nova: _nova.text);
      if (mounted) Navigator.pop(context, true);
    } on RegraException catch (e) {
      if (mounted) setState(() => _erro = e.motivo);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Widget _campo(String rotulo, TextEditingController controller, String? Function(String?) validar,
          {bool escondido = true}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(labelText: rotulo),
          obscureText: escondido,
          validator: validar,
        ),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.titulo),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.pedirNome)
                  _campo('Nome', _nome, (v) => v!.trim().isEmpty ? 'Informe o nome' : null, escondido: false),
                if (widget.pedirAtual)
                  _campo('Senha de hoje', _atual, (v) => v!.isEmpty ? 'Informe a senha de hoje' : null),
                _campo('Senha nova', _nova, validarSenhaNova),
                _campo('Repita a senha nova', _repetir,
                    (v) => v == _nova.text ? null : 'As senhas não são iguais'),
                if (_erro != null)
                  Text(_erro!, style: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(onPressed: _ocupado ? null : _salvar, child: Text(widget.botao)),
        ],
      );
}
