import 'package:flutter/material.dart';
import '../dados/loja.dart';
import '../regras/atendimento.dart';

/// Pede o nome e a senha. No primeiro acesso, cria o perfil do dono.
class EntrarPage extends StatefulWidget {
  const EntrarPage({super.key});

  @override
  State<EntrarPage> createState() => _EntrarPageState();
}

class _EntrarPageState extends State<EntrarPage> {
  final Loja _loja = Loja();
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _senhaController = TextEditingController();
  final _repetirController = TextEditingController();

  bool _ocupado = false;
  String? _erro;
  bool _podeEncerrar = false;

  bool get _criando => _loja.entrada == Entrada.primeiroAcesso;

  @override
  void dispose() {
    _nomeController.dispose();
    _senhaController.dispose();
    _repetirController.dispose();
    super.dispose();
  }

  Future<void> _entrar({bool encerrarOutro = false}) async {
    if (_ocupado || !_formKey.currentState!.validate()) return;
    setState(() {
      _ocupado = true;
      _erro = null;
      _podeEncerrar = false;
    });
    try {
      if (_criando) {
        await _loja.criarDono(_nomeController.text, _senhaController.text);
      } else {
        await _loja.entrar(_nomeController.text, _senhaController.text, encerrarOutro: encerrarOutro);
      }
    } on RegraException catch (e) {
      _erro = e.motivo;
      _podeEncerrar = e is PerfilEmOutroAparelho && e.podeEncerrar;
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.phonelink_setup, size: 56, color: Color(0xFF1565C0)),
                const SizedBox(height: 12),
                const Text(
                  'Telecell Mobile',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: _loja,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _conteudo(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _conteudo() => switch (_loja.entrada) {
        Entrada.procurando => const [Center(child: CircularProgressIndicator())],
        Entrada.semServidor => [
            const Text(
              'Não achei o servidor da loja. Veja se o PC do servidor está ligado '
              'e se este aparelho está no Wi-Fi da loja.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _botao('Tentar de Novo', _loja.conhecer),
          ],
        Entrada.primeiroAcesso when !_loja.noPc => [
            const Text(
              'O sistema ainda não tem o perfil do dono. Ele só pode ser criado no '
              'PC do servidor, pelo endereço que começa com "localhost".',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _botao('Já Criei', _loja.conhecer),
          ],
        _ => [_formulario()],
      };

  Widget _formulario() {
    final aviso = _erro ?? _loja.avisoDeSaida;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_criando) ...[
              const Text(
                'Primeiro acesso: crie o perfil do dono. Ele cria os outros perfis '
                'e cuida da cópia de segurança.',
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person)),
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o seu nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _senhaController,
              decoration: const InputDecoration(labelText: 'Senha', prefixIcon: Icon(Icons.lock)),
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: _criando ? TextInputAction.next : TextInputAction.done,
              onFieldSubmitted: _criando ? null : (_) => _entrar(),
              validator: (v) => _criando
                  ? validarSenhaNova(v)
                  : v == null || v.isEmpty
                      ? 'Informe a senha'
                      : null,
            ),
            if (_criando) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _repetirController,
                decoration: const InputDecoration(labelText: 'Repita a senha', prefixIcon: Icon(Icons.lock)),
                obscureText: true,
                onFieldSubmitted: (_) => _entrar(),
                validator: (v) => v == _senhaController.text ? null : 'As senhas não são iguais',
              ),
            ],
            if (aviso != null) ...[
              const SizedBox(height: 14),
              Text(aviso, style: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.bold)),
            ],
            const SizedBox(height: 18),
            _botao(_criando ? 'Criar Perfil do Dono' : 'Entrar', _entrar),
            if (_podeEncerrar) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _ocupado ? null : () => _entrar(encerrarOutro: true),
                child: const Text('Encerrar o Outro e Entrar Aqui'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _botao(String texto, VoidCallback aoTocar) => SizedBox(
        height: 48,
        child: ElevatedButton(
          onPressed: _ocupado ? null : aoTocar,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(texto, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
}

/// O mesmo limite que o servidor confere.
String? validarSenhaNova(String? senha) =>
    senha == null || senha.length < 8 ? 'Use pelo menos 8 caracteres' : null;
