import 'package:flutter/material.dart';
import '../dados/loja.dart';
import '../regras/atendimento.dart';
import 'registros_card.dart';

/// A situação da cópia de segurança, na tela do dono.
class CopiaCard extends StatefulWidget {
  const CopiaCard({super.key});

  @override
  State<CopiaCard> createState() => _CopiaCardState();
}

class _CopiaCardState extends State<CopiaCard> {
  final Loja _loja = Loja();
  SituacaoDasCopias? _situacao;
  bool _copiando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final situacao = await _loja.situacaoDasCopias();
      if (mounted) setState(() => _situacao = situacao);
    } on RegraException {
      // A tela dos perfis já avisa que o servidor não respondeu.
    }
  }

  Future<void> _copiar() async {
    setState(() => _copiando = true);
    var aviso = 'Cópia feita!';
    try {
      await _loja.copiarAgora();
    } on RegraException catch (e) {
      aviso = e.motivo;
    }
    if (!mounted) return;
    setState(() => _copiando = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(aviso)));
    await _carregar();
  }

  Future<void> _configurar() async {
    final salvou = await showDialog<bool>(
      context: context,
      builder: (_) => _AjustesDialog(atual: _situacao!),
    );
    if (salvou == true) await _copiar();
  }

  @override
  Widget build(BuildContext context) {
    final situacao = _situacao;
    if (situacao == null) return const SizedBox.shrink();
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.backup_outlined, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text('Cópia de Segurança', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            for (final aviso in situacao.avisos)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  aviso,
                  style: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            if (situacao.configurada) ...[
              _linha('Todo dia, na nuvem', situacao.ultimaNuvem),
              _linha('Toda semana, no HD externo', situacao.ultimaHd),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (situacao.configurada)
                  ElevatedButton(
                    onPressed: _copiando ? null : _copiar,
                    child: Text(_copiando ? 'Copiando...' : 'Copiar Agora'),
                  ),
                if (_loja.noPc)
                  OutlinedButton(
                    onPressed: _copiando ? null : _configurar,
                    child: const Text('Pastas e Senha'),
                  )
                else
                  const Text('As pastas e a senha só mudam no PC do servidor.', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _linha(String titulo, DateTime? ultima) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          '$titulo: ${ultima == null ? 'nenhuma ainda' : 'última em ${diaEHora(ultima)}'}',
          style: const TextStyle(fontSize: 13),
        ),
      );
}

class _AjustesDialog extends StatefulWidget {
  final SituacaoDasCopias atual;

  const _AjustesDialog({required this.atual});

  @override
  State<_AjustesDialog> createState() => _AjustesDialogState();
}

class _AjustesDialogState extends State<_AjustesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nuvem = TextEditingController(text: widget.atual.nuvem);
  late final _hd = TextEditingController(text: widget.atual.hd);
  final _senha = TextEditingController();
  final _repetir = TextEditingController();
  bool _ocupado = false;
  String? _erro;

  @override
  void dispose() {
    for (final c in [_nuvem, _hd, _senha, _repetir]) {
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
      await Loja().configurarCopias(
        nuvem: _nuvem.text,
        hd: _hd.text,
        senha: _senha.text.isEmpty ? null : _senha.text,
      );
      if (mounted) Navigator.pop(context, true);
    } on RegraException catch (e) {
      if (mounted) setState(() => _erro = e.motivo);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nova = !widget.atual.configurada;
    return AlertDialog(
      title: const Text('Cópia de Segurança'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nuvem,
                decoration: const InputDecoration(
                  labelText: 'Pasta da nuvem neste PC',
                  helperText: r'Ex.: C:\Users\Loja\OneDrive\Telecell',
                ),
                validator: (v) => v!.trim().isEmpty ? 'Informe a pasta' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hd,
                decoration: const InputDecoration(
                  labelText: 'Pasta no HD externo',
                  helperText: r'Ex.: E:\Telecell, com o HD ligado',
                ),
                validator: (v) => v!.trim().isEmpty ? 'Informe a pasta' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senha,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Senha da cópia',
                  helperText: nova ? 'Pelo menos 12 caracteres' : 'Vazio: continua a mesma',
                ),
                validator: (v) =>
                    v!.length < 12 && (nova || v.isNotEmpty) ? 'Use pelo menos 12 caracteres' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _repetir,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Repita a senha da cópia'),
                validator: (v) => v == _senha.text ? null : 'As senhas não são iguais',
              ),
              const SizedBox(height: 14),
              const Text(
                'Sem esta senha, ninguém abre a cópia, nem você. Escreva em um papel e '
                'guarde longe do PC.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              if (_erro != null) ...[
                const SizedBox(height: 10),
                Text(_erro!, style: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.bold)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(onPressed: _ocupado ? null : _salvar, child: const Text('Salvar e Copiar')),
      ],
    );
  }
}
