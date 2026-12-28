import 'package:flutter/material.dart';
import '../dados/loja.dart';
import '../regras/atendimento.dart';
import 'copia_card.dart';
import 'moldura.dart';
import 'registros_card.dart';
import 'senha_dialog.dart';

/// Só o dono abre: cuida da cópia de segurança e dos perfis, e vê o que foi apagado.
class PerfisPage extends StatefulWidget {
  const PerfisPage({super.key});

  @override
  State<PerfisPage> createState() => _PerfisPageState();
}

class _PerfisPageState extends State<PerfisPage> {
  final Loja _loja = Loja();
  List<PerfilDaEquipe> _perfis = [];
  List<RegistroLido> _registros = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final perfis = await _loja.listarPerfis();
      final registros = await _loja.registroGeral();
      if (!mounted) return;
      setState(() {
        _perfis = perfis;
        _registros = registros;
      });
    } on RegraException catch (e) {
      _avisar(e.motivo);
    }
    if (mounted) setState(() => _carregando = false);
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _fazer(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      _avisar(sucesso);
    } on RegraException catch (e) {
      _avisar(e.motivo);
    }
    if (mounted) await _carregar();
  }

  Future<void> _criar() async {
    final criou = await showDialog<bool>(
      context: context,
      builder: (_) => SenhaDialog(
        titulo: 'Novo Perfil',
        botao: 'Criar',
        pedirNome: true,
        aoSalvar: ({required nome, required atual, required nova}) => _loja.criarPerfil(nome, nova),
      ),
    );
    if (criou == true) await _carregar();
  }

  Future<void> _novaSenha(PerfilDaEquipe perfil) async {
    final trocou = await showDialog<bool>(
      context: context,
      builder: (_) => SenhaDialog(
        titulo: 'Senha Nova para ${perfil.nome}',
        botao: 'Trocar',
        aoSalvar: ({required nome, required atual, required nova}) => _loja.novaSenha(perfil.id, nova),
      ),
    );
    if (trocou == true) await _carregar();
  }

  Future<void> _encerrar(PerfilDaEquipe perfil) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Encerrar Acesso'),
        content: Text('${perfil.nome} sai de ${perfil.aparelho} agora. O que estiver digitado e não '
            'gravado naquele aparelho se perde.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Encerrar')),
        ],
      ),
    );
    if (confirmar == true) {
      await _fazer(() => _loja.encerrarAcesso(perfil.id), 'Acesso de ${perfil.nome} encerrado.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Equipe e Cópia de Segurança'),
        automaticallyImplyLeading: !ehComputador(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _criar,
        icon: const Icon(Icons.person_add),
        label: const Text('Novo Perfil'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final cartao in [
                  const CopiaCard(),
                  const SizedBox(height: 16),
                  for (final perfil in _perfis) _buildPerfil(perfil),
                  const SizedBox(height: 16),
                  RegistrosCard(titulo: 'Apagados, Cadastros e Perfis', registros: _registros),
                ])
                  LarguraDeLeitura(child: cartao),
              ],
            ),
    );
  }

  Widget _buildPerfil(PerfilDaEquipe perfil) {
    final situacao = !perfil.ativo
        ? 'Desativado'
        : perfil.aparelho == null
            ? 'Não está aberto em nenhum aparelho'
            : 'Aberto em ${perfil.aparelho}, desde ${diaEHora(perfil.desde!)}';
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(perfil.dono ? Icons.verified_user : Icons.person, color: const Color(0xFF1565C0)),
        title: Text(perfil.dono ? '${perfil.nome} (dono)' : perfil.nome),
        subtitle: Text(situacao),
        trailing: perfil.dono
            ? null
            : PopupMenuButton<VoidCallback>(
                tooltip: 'Opções de ${perfil.nome}',
                onSelected: (acao) => acao(),
                itemBuilder: (_) => [
                  if (perfil.aparelho != null)
                    PopupMenuItem(value: () => _encerrar(perfil), child: const Text('Encerrar acesso')),
                  PopupMenuItem(value: () => _novaSenha(perfil), child: const Text('Dar senha nova')),
                  PopupMenuItem(
                    value: () => _fazer(
                      () => _loja.ativarPerfil(perfil.id, !perfil.ativo),
                      perfil.ativo ? '${perfil.nome} não entra mais.' : '${perfil.nome} pode entrar.',
                    ),
                    child: Text(perfil.ativo ? 'Desativar' : 'Reativar'),
                  ),
                ],
              ),
      ),
    );
  }
}
