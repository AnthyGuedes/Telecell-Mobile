import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../dados/loja.dart';
import '../regras/atendimento.dart';
import 'enderecos.dart';
import 'mouse.dart' if (dart.library.js_interop) 'mouse_web.dart';
import 'senha_dialog.dart';

/// Windows, Mac ou Linux, com mouse e janela larga. Celular e tablet ficam de
/// fora mesmo deitados. O mouse conta porque um tablet Android pode se
/// apresentar como Linux.
bool ehComputador(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 1000 &&
    const [TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux]
        .contains(defaultTargetPlatform) &&
    temMouse;

/// Troca de tela pelo menu: por baixo fica só o painel.
void irPara(BuildContext context, String endereco) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    endereco,
    (tela) => endereco != Enderecos.painel && tela.settings.name == Enderecos.painel,
  );
}

/// Põe o menu ao lado da tela no computador. Nos outros aparelhos, só a tela.
class Moldura extends StatefulWidget {
  final String endereco;
  final Widget child;

  const Moldura({super.key, required this.endereco, required this.child});

  static MolduraState? de(BuildContext context) => context.findAncestorStateOfType<MolduraState>();

  @override
  State<Moldura> createState() => MolduraState();
}

class MolduraState extends State<Moldura> {
  /// A tela diz aqui como saber se há algo digitado e não salvo.
  bool Function()? temAlgoDigitado;

  Future<bool> podeSair() async {
    if (!(temAlgoDigitado?.call() ?? false)) return true;
    final descartar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar o que foi digitado?'),
        content: const Text('Há algo nesta tela que ainda não foi salvo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Continuar Aqui')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Descartar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return descartar ?? false;
  }

  Future<void> _ir(String endereco) async {
    if (await podeSair() && mounted) irPara(context, endereco);
  }

  // O botão de voltar do navegador também pergunta
  Future<void> _voltar(bool jaVoltou) async {
    if (!jaVoltou && await podeSair() && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final computador = ehComputador(context);
    final primeira = ModalRoute.of(context)?.isFirst ?? true;
    return PopScope(
      canPop: !computador || primeira,
      onPopInvokedWithResult: (jaVoltou, _) => _voltar(jaVoltou),
      child: Row(
        children: [
          if (computador) _buildMenu(),
          // A chave mantém o que foi digitado se a janela mudar de tamanho
          Expanded(key: const ValueKey('tela'), child: widget.child),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    final perfil = Loja().perfil;
    return Material(
      color: const Color(0xFF0D47A1),
      child: SizedBox(
        width: 216,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(
              height: kToolbarHeight,
              child: Row(
                children: [
                  SizedBox(width: 20),
                  Icon(Icons.phonelink_setup, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Telecell',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(10),
                children: [
                  _buildBotao(Icons.add_circle_outline, 'Nova OS', Enderecos.novaOs),
                  _buildBotao(Icons.assignment_outlined, 'Novo Orçamento', Enderecos.novoOrcamento),
                  const SizedBox(height: 14),
                  _buildItem(Icons.dashboard_outlined, 'Painel', Enderecos.painel),
                  _buildItem(Icons.format_list_bulleted, 'Ordens', Enderecos.ordens),
                  _buildItem(Icons.people_outline, 'Clientes', Enderecos.clientes),
                  _buildItem(Icons.analytics_outlined, 'Estoque', Enderecos.estoque),
                  if (perfil?.dono ?? false)
                    _buildItem(Icons.admin_panel_settings_outlined, 'Equipe e Cópia', Enderecos.equipe),
                ],
              ),
            ),
            MenuDoPerfil(
              antesDeSair: podeSair,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(Icons.account_circle, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(perfil?.nome ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const Icon(Icons.expand_less, color: Colors.white70),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotao(IconData icone, String texto, String endereco) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: ElevatedButton.icon(
          onPressed: () => _ir(endereco),
          icon: Icon(icone, size: 20),
          label: Text(texto),
          style: ElevatedButton.styleFrom(
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(42),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0D47A1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );

  Widget _buildItem(IconData icone, String texto, String endereco) => ListTile(
        dense: true,
        leading: Icon(icone),
        title: Text(texto, style: const TextStyle(fontSize: 14)),
        selected: _marcado == endereco,
        iconColor: Colors.white70,
        textColor: Colors.white,
        selectedColor: Colors.white,
        selectedTileColor: Colors.white24,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: () => _ir(endereco),
      );

  // Com filtro ou com uma OS aberta, a tela continua sendo a de ordens
  String get _marcado {
    final endereco = widget.endereco;
    if (endereco == Enderecos.clientes) return endereco;
    final caminho = Uri.parse(endereco).path;
    return caminho == '/detalhes-os' ? Enderecos.ordens : caminho == '/cadastro-os' ? '' : caminho;
  }
}

/// Trocar a senha e sair, e a equipe onde não há o menu lateral.
class MenuDoPerfil extends StatelessWidget {
  final VoidCallback? abrirEquipe;
  final Future<bool> Function()? antesDeSair;
  final Widget? child;

  const MenuDoPerfil({super.key, this.abrirEquipe, this.antesDeSair, this.child});

  Future<void> _sair(ScaffoldMessengerState avisos) async {
    if (!(await antesDeSair?.call() ?? true)) return;
    try {
      await Loja().sair();
    } on RegraException catch (e) {
      avisos.showSnackBar(SnackBar(content: Text(e.motivo)));
    }
  }

  Future<void> _trocarSenha(BuildContext context, ScaffoldMessengerState avisos) async {
    final trocou = await showDialog<bool>(
      context: context,
      builder: (_) => SenhaDialog(
        titulo: 'Trocar Minha Senha',
        botao: 'Trocar',
        pedirAtual: true,
        aoSalvar: ({required nome, required atual, required nova}) => Loja().trocarSenha(atual, nova),
      ),
    );
    if (trocou == true) avisos.showSnackBar(const SnackBar(content: Text('Senha trocada!')));
  }

  @override
  Widget build(BuildContext context) {
    final avisos = ScaffoldMessenger.of(context);
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Meu perfil',
      icon: child == null ? const Icon(Icons.account_circle, color: Colors.white) : null,
      onSelected: (acao) => acao(),
      itemBuilder: (_) => [
        if (abrirEquipe != null)
          PopupMenuItem(value: abrirEquipe, child: const Text('Equipe e cópia de segurança')),
        PopupMenuItem(value: () => _trocarSenha(context, avisos), child: const Text('Trocar minha senha')),
        PopupMenuItem(value: () => _sair(avisos), child: const Text('Sair deste aparelho')),
      ],
      child: child,
    );
  }
}

/// No computador, não deixa o conteúdo esticar pela tela toda.
class LarguraDeLeitura extends StatelessWidget {
  final double maxima;
  final Widget child;

  const LarguraDeLeitura({super.key, this.maxima = 900, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ehComputador(context) ? maxima : double.infinity),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );
}
