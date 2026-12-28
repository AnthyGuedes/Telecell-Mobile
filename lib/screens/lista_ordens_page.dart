import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import '../dados/loja.dart';
import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';
import '../regras/identificacao.dart';
import 'atualiza_sozinha.dart';
import 'cadastro_os_page.dart';
import 'detalhes_os_page.dart';
import 'enderecos.dart';
import 'linha_da_ordem.dart';
import 'moldura.dart';

class ListaOrdensPage extends StatefulWidget {
  /// Começa na aba de clientes.
  final bool clientes;

  /// Mostra só as ordens com este status.
  final String? status;

  /// No computador, a OS que já começa aberta ao lado da lista.
  final int? aberta;

  const ListaOrdensPage({super.key, this.clientes = false, this.status, this.aberta});

  @override
  State<ListaOrdensPage> createState() => _ListaOrdensPageState();
}

class _ListaOrdensPageState extends State<ListaOrdensPage> with SingleTickerProviderStateMixin, AtualizaSozinha {
  final Loja _loja = Loja();
  late TabController _tabController;
  
  // Dados de Ordens
  List<OrdemComCliente> _todasAsOrdens = [];
  List<OrdemComCliente> _ordensExibidas = [];
  bool _carregandoOrdens = true;
  late String _filtroStatus = widget.status ?? 'Todos';
  String _filtroTipo = 'Todos';
  String _buscaOrdemQuery = '';

  // Dados de Clientes
  List<Cliente> _todosOsClientes = [];
  List<Cliente> _clientesExibidos = [];
  bool _carregandoClientes = true;
  String _buscaClienteQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.clientes ? 1 : 0);
    _carregarOrdens();
    _carregarClientes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  late int? _aberta = widget.aberta;

  // Uma chave por OS aberta: trocar de OS fecha a anterior, que solta a trava
  // dela, e mudar o tamanho da janela não perde o que foi digitado.
  GlobalKey _chaveDaAberta = GlobalKey();

  Future<void> _abrirOrdem(int id) async {
    if (!ehComputador(context)) {
      await Navigator.pushNamed(context, Enderecos.os(id));
      return _carregarOrdens();
    }
    if (id == _aberta || !(await Moldura.de(context)?.podeSair() ?? true) || !mounted) return;
    _mostrarAoLado(id);
  }

  void _mostrarAoLado(int? id) {
    setState(() {
      _aberta = id;
      _chaveDaAberta = GlobalKey();
    });
    // Atualizar a página volta para esta OS
    SystemNavigator.routeInformationUpdated(
      uri: Uri.parse(id != null
          ? Enderecos.os(id)
          : _filtroStatus == 'Todos'
              ? Enderecos.ordens
              : Enderecos.ordensCom(_filtroStatus)),
      replace: true,
    );
    atualizarEmSilencio();
  }

  Future<void> _carregarOrdens() async {
    if (!mounted) return; // O menu pode ter fechado esta tela
    setState(() {
      _carregandoOrdens = true;
    });
    try {
      final ordens = await _loja.listarOrdensComCliente();
      if (!mounted) return;
      setState(() {
        _todasAsOrdens = ordens;
        _aplicarFiltrosOrdens();
        _carregandoOrdens = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregandoOrdens = false;
      });
      _mostrarMensagem('Erro ao carregar ordens: $e');
    }
  }

  Future<void> _carregarClientes() async {
    if (!mounted) return; // O menu pode ter fechado esta tela
    setState(() {
      _carregandoClientes = true;
    });
    try {
      final clientes = await _loja.listarClientes();
      if (!mounted) return;
      setState(() {
        _todosOsClientes = clientes;
        _filtrarClientes(_buscaClienteQuery);
        _carregandoClientes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregandoClientes = false;
      });
      _mostrarMensagem('Erro ao carregar clientes: $e');
    }
  }

  @override
  Future<void> atualizarEmSilencio() async {
    try {
      final ordens = await _loja.listarOrdensComCliente();
      final clientes = await _loja.listarClientes();
      if (!mounted) return;
      _todasAsOrdens = ordens;
      _todosOsClientes = clientes;
      _aplicarFiltrosOrdens();
      _filtrarClientes(_buscaClienteQuery);
    } on RegraException {
      // Tenta de novo daqui a pouco.
    }
  }

  void _aplicarFiltrosOrdens() {
    setState(() {
      _ordensExibidas = _todasAsOrdens.where((item) {
        // Filtro por busca de texto
        final query = _buscaOrdemQuery.toLowerCase();
        final matchBusca = query.isEmpty ||
            item.cliente.nome.toLowerCase().contains(query) ||
            item.cliente.cpf.toLowerCase().contains(normalizarCpf(query)) ||
            item.nomeAparelho.toLowerCase().contains(query) ||
            '#${item.ordem.id}' == query ||
            item.ordem.id.toString() == query;

        // Filtro de Status
        bool matchStatus = true;
        if (_filtroStatus != 'Todos') {
          matchStatus = item.ordem.status == _filtroStatus;
        }

        // Filtro de Tipo (OS ou Orçamento)
        bool matchTipo = true;
        if (_filtroTipo != 'Todos') {
          final isOrcamento = item.ordem.tipoRegistro.toLowerCase().contains('orç') || 
                             item.ordem.tipoRegistro.toLowerCase().contains('orc');
          if (_filtroTipo == 'OS') {
            matchTipo = !isOrcamento;
          } else if (_filtroTipo == 'Orçamento') {
            matchTipo = isOrcamento;
          }
        }

        return matchBusca && matchStatus && matchTipo;
      }).toList();

      // Ordenação alfabética pelo nome do cliente (A-Z)
      _ordensExibidas.sort((a, b) => a.cliente.nome.toLowerCase().compareTo(b.cliente.nome.toLowerCase()));
    });
  }

  void _filtrarClientes(String query) {
    setState(() {
      _buscaClienteQuery = query;
      if (query.isEmpty) {
        _clientesExibidos = List.from(_todosOsClientes);
      } else {
        final lower = query.toLowerCase();
        _clientesExibidos = _todosOsClientes.where((c) {
          return c.nome.toLowerCase().contains(lower) ||
              c.cpf.toLowerCase().contains(normalizarCpf(lower)) ||
              c.telefone.toLowerCase().contains(lower);
        }).toList();
      }
    });
  }

  void _mostrarMensagem(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // Abre janela para criar um novo cliente
  void _mostrarDialogoCriarCliente() {
    final nomeController = TextEditingController();
    final cpfController = TextEditingController();
    final telefoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.person_add, color: Color(0xFF1565C0)),
              SizedBox(width: 10),
              Text('Novo Cliente'),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome Completo',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nome é obrigatório' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefoneController,
                    decoration: const InputDecoration(
                      labelText: 'Telefone',
                      prefixIcon: Icon(Icons.phone),
                      hintText: '(DD) 9XXXX-XXXX',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Telefone é obrigatório' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cpfController,
                    decoration: const InputDecoration(
                      labelText: 'CPF',
                      prefixIcon: Icon(Icons.badge),
                      hintText: '000.000.000-00',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.trim().isEmpty ? 'CPF é obrigatório' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    final existente = await _loja.buscarClientePorCpf(cpfController.text);
                    if (!context.mounted) return;
                    if (existente != null) {
                      if (!await usarCadastroExistente(context, existente) || !context.mounted) return;
                      Navigator.pop(context);
                      _mostrarHistoricoCliente(existente);
                      return;
                    }
                    await _loja.inserirCliente(
                      nome: nomeController.text,
                      telefone: telefoneController.text,
                      cpf: cpfController.text,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    _mostrarMensagem('Cliente cadastrado com sucesso!');
                    _carregarClientes();
                  } on RegraException catch (e) {
                    if (!context.mounted) return;
                    _avisarImpedimento(e.motivo);
                  } catch (e) {
                    if (!context.mounted) return;
                    _mostrarMensagem('Erro ao cadastrar: $e');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  // Abre janela para editar cliente
  void _mostrarDialogoEditarCliente(Cliente cliente) {
    final nomeController = TextEditingController(text: cliente.nome);
    final cpfController = TextEditingController(text: cliente.cpfFormatado);
    final telefoneController = TextEditingController(text: cliente.telefone);
    final formKey = GlobalKey<FormState>();
    var antes = cliente;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.edit, color: Color(0xFF1565C0)),
              SizedBox(width: 10),
              Text('Editar Cliente'),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome Completo', prefixIcon: Icon(Icons.person)),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nome é obrigatório' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefoneController,
                    decoration: const InputDecoration(labelText: 'Telefone', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Telefone é obrigatório' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cpfController,
                    decoration: const InputDecoration(labelText: 'CPF', prefixIcon: Icon(Icons.badge)),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.trim().isEmpty ? 'CPF é obrigatório' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final clienteAtualizado = Cliente(
                    id: cliente.id,
                    nome: nomeController.text.trim(),
                    telefone: telefoneController.text.trim(),
                    cpf: cpfController.text.trim(),
                  );
                  try {
                    await _loja.atualizarCliente(clienteAtualizado, antes: antes);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    _mostrarMensagem('Cliente atualizado!');
                    _carregarClientes();
                    _carregarOrdens(); // Atualiza também ordens, pois o nome do cliente pode ter mudado
                  } on RegraException catch (e) {
                    // Depois do aviso, salvar de novo é escolha da pessoa.
                    if (e is CadastroMudou) antes = e.atual;
                    if (!context.mounted) return;
                    _avisarImpedimento(e.motivo);
                  } catch (e) {
                    if (!context.mounted) return;
                    _mostrarMensagem('Erro ao atualizar: $e');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  // Em janela própria: com outra janela aberta, o aviso de rodapé ficaria atrás
  void _avisarImpedimento(String motivo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ação Impedida'),
        content: Text(motivo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ok'),
          )
        ],
      ),
    );
  }

  // Deleta o cliente (se não houver ordens vinculadas, ou confirma)
  void _excluirCliente(Cliente cliente) async {
    final List<OrdemComCliente> ordens;
    try {
      ordens = await _loja.listarOrdensComCliente(clienteId: cliente.id);
    } on RegraException catch (e) {
      if (mounted) _mostrarMensagem(e.motivo);
      return;
    }
    if (!mounted) return;
    if (ordens.isNotEmpty) {
      _avisarImpedimento(
        'Não é possível excluir o cliente ${cliente.nome} porque ele possui ${ordens.length} ordens de serviço ativas no histórico. Exclua as ordens de serviço primeiro.',
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir o cliente ${cliente.nome}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar', style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (!mounted) return;
    if (confirmar == true) {
      try {
        await _loja.excluirCliente(cliente.id);
        if (!mounted) return;
        _mostrarMensagem('Cliente excluído!');
        _carregarClientes();
      } catch (e) {
        if (!mounted) return;
        _mostrarMensagem('Erro ao excluir cliente: $e');
      }
    }
  }

  // Exibe o histórico de Ordens de Serviço vinculadas ao cliente (Relação 1:N)
  void _mostrarHistoricoCliente(Cliente cliente) async {
    setState(() {
      _carregandoClientes = true;
    });
    
    try {
      final ordens = await _loja.listarOrdensComCliente(clienteId: cliente.id);
      if (!mounted) return;
      setState(() {
        _carregandoClientes = false;
      });

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Color(0xFFF5F7FA),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                // Barra de arrasto visual
                const SizedBox(height: 12),
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),
                const SizedBox(height: 16),
                
                // Detalhes do Cliente
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.1),
                        child: const Icon(Icons.person, color: Color(0xFF1565C0), size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cliente.nome,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'CPF: ${cliente.cpfFormatado} • Tel: ${cliente.telefone}',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                
                // Cabeçalho Histórico
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Histórico de Serviços (1:N)',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF1565C0).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          '${ordens.length} registro(s)',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Lista de Ordens
                Expanded(
                  child: ordens.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_turned_in, size: 54, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text('Nenhum serviço registrado para este cliente.', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: ordens.length,
                          itemBuilder: (context, index) {
                            final item = ordens[index];
                            final ordem = item.ordem;
                            
                            Color statusColor;
                            switch (ordem.status.toLowerCase()) {
                              case 'pendente':
                                statusColor = const Color(0xFFE67E22);
                                break;
                              case 'em manutenção':
                                statusColor = const Color(0xFF2980B9);
                                break;
                               case 'aguardando retirada':
                                statusColor = const Color(0xFF8E44AD);
                                break;
                              case 'concluído':
                                statusColor = const Color(0xFF27AE60);
                                break;
                              default:
                                statusColor = Colors.grey;
                            }

                            final isOrc = ordem.tipoRegistro.toLowerCase().contains('orç') ||
                                          ordem.tipoRegistro.toLowerCase().contains('orc');

                            return Card(
                              color: Colors.white,
                              elevation: 1,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                title: Text(item.nomeAparelho, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('CPF: ${cliente.cpfFormatado}', style: const TextStyle(fontSize: 12)),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Entrada: ${ordem.dataEntrada.day.toString().padLeft(2, '0')}/${ordem.dataEntrada.month.toString().padLeft(2, '0')}/${ordem.dataEntrada.year}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                      child: Text(ordem.status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      ordem.valorCentavos != null ? formatarReais(ordem.valorCentavos!) : 'Orçamento',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: isOrc ? const Color(0xFF00897B) : const Color(0xFF1565C0),
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.pop(context); // fecha bottom sheet
                                  if (ehComputador(this.context)) {
                                    irPara(this.context, Enderecos.os(item.ordem.id));
                                    return;
                                  }
                                  Navigator.pushNamed(context, Enderecos.os(item.ordem.id)).then((_) {
                                    _carregarOrdens();
                                    _carregarClientes();
                                  });
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregandoClientes = false;
      });
      _mostrarMensagem('Erro ao carregar histórico: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final computador = ehComputador(context);
    if (computador && _tabController.index == 1) return _buildClientesNoComputador();
    if (computador || _aberta != null) return _buildLadoALado(computador);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Gerenciador Telecell', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.blue[100],
          labelStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(icon: Icon(Icons.assignment), text: 'Serviços & Orçamentos'),
            Tab(icon: Icon(Icons.people), text: 'Nossos Clientes'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _carregarOrdens();
              _carregarClientes();
            },
          )
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ABA 1: SERVIÇOS & ORÇAMENTOS
          _buildServicosTab(),
          
          // ABA 2: CLIENTES
          _buildClientesTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_tabController.index == 0) {
            // Nova OS
            Navigator.pushNamed(context, Enderecos.novaOs).then((_) => _carregarOrdens());
          } else {
            // Novo Cliente
            _mostrarDialogoCriarCliente();
          }
        },
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildAtualizar() => IconButton(
        icon: const Icon(Icons.refresh),
        tooltip: 'Atualizar',
        onPressed: () {
          _carregarOrdens();
          _carregarClientes();
        },
      );

  Widget _buildClientesNoComputador() => Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('Clientes'),
          automaticallyImplyLeading: false,
          actions: [_buildAtualizar()],
        ),
        body: LarguraDeLeitura(child: _buildClientesTab()),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _mostrarDialogoCriarCliente,
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add),
          label: const Text('Novo Cliente'),
        ),
      );

  // A lista à esquerda e a OS à direita. Se a janela ficar estreita com uma OS
  // aberta, só ela aparece.
  Widget _buildLadoALado(bool computador) {
    final aberta = _aberta;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Row(
        children: [
          if (computador) ...[
            SizedBox(
              width: (MediaQuery.sizeOf(context).width * 0.28).clamp(330, 460),
              child: Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  title: const Text('Ordens'),
                  automaticallyImplyLeading: false,
                  actions: [_buildAtualizar()],
                ),
                body: _buildServicosTab(),
              ),
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(
            child: aberta == null
                ? Center(
                    child: Text('Clique em uma ordem para abrir aqui.',
                        style: TextStyle(fontSize: 15, color: Colors.grey[600])),
                  )
                : DetalhesOsPage(
                    key: _chaveDaAberta,
                    ordemId: aberta,
                    aoFechar: () => _mostrarAoLado(null),
                    aoAbrirOutra: _abrirOrdem,
                    aoMudar: atualizarEmSilencio,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicosTab() {
    if (_carregandoOrdens) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Barra de Pesquisa de Ordens
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _buscaOrdemQuery = val;
                });
                _aplicarFiltrosOrdens();
              },
              decoration: const InputDecoration(
                hintText: 'Pesquisar ordem por nome, modelo, CPF ou #ID...',
                prefixIcon: Icon(Icons.search, color: Color(0xFF1565C0)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        
        // Filtros (Tipo e Status)
        ehComputador(context) ? _buildFiltrosEmLinha() : _buildFiltrosBar(),

        // Lista de Ordens
        Expanded(
          child: _ordensExibidas.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.layers_clear_outlined, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Nenhuma ordem de serviço encontrada.', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: ehComputador(context)
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  itemCount: _ordensExibidas.length,
                  itemBuilder: (context, index) {
                    final item = _ordensExibidas[index];
                    return ehComputador(context)
                        ? LinhaDaOrdem(
                            item: item,
                            aberta: item.ordem.id == _aberta,
                            aoTocar: () => _abrirOrdem(item.ordem.id),
                          )
                        : _buildOrdemCard(item);
                  },
                ),
        ),
      ],
    );
  }

  static const _todosOsStatus = ['Todos', 'Pendente', 'Em Manutenção', 'Aguardando Retirada', 'Concluído'];
  static const _todosOsTipos = ['Todos', 'OS', 'Orçamento'];

  // Na lista estreita do computador, os botões de filtro não cabem
  Widget _buildFiltrosEmLinha() {
    Widget filtro(String nome, String valor, List<String> opcoes, ValueChanged<String> aoMudar) =>
        DropdownButtonFormField<String>(
          value: opcoes.contains(valor) ? valor : 'Todos',
          isExpanded: true,
          isDense: true,
          decoration: InputDecoration(labelText: nome),
          items: [
            for (final opcao in opcoes)
              DropdownMenuItem(
                value: opcao,
                child: Text(opcao, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
              ),
          ],
          onChanged: (nova) {
            aoMudar(nova!);
            _aplicarFiltrosOrdens();
          },
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          Expanded(flex: 2, child: filtro('Tipo', _filtroTipo, _todosOsTipos, (v) => _filtroTipo = v)),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: filtro('Status', _filtroStatus, _todosOsStatus, (v) => _filtroStatus = v)),
        ],
      ),
    );
  }

  Widget _buildFiltrosBar() {
    final statusList = _todosOsStatus;
    final tiposList = _todosOsTipos;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filtro por Tipo
          Row(
            children: [
              Text('Tipo:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600])),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: tiposList.map((tipo) {
                      final isSelected = _filtroTipo == tipo;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tipo, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _filtroTipo = tipo;
                              });
                              _aplicarFiltrosOrdens();
                            }
                          },
                          selectedColor: const Color(0xFF1565C0),
                          backgroundColor: const Color(0xFFF1F3F5),
                          checkmarkColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Filtro por Status
          Row(
            children: [
              Text('Status:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600])),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: statusList.map((status) {
                      final isSelected = _filtroStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(status, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _filtroStatus = status;
                              });
                              _aplicarFiltrosOrdens();
                            }
                          },
                          selectedColor: const Color(0xFFE67E22),
                          backgroundColor: const Color(0xFFF1F3F5),
                          checkmarkColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdemCard(OrdemComCliente item) {
    Color statusColor;
    switch (item.ordem.status.toLowerCase()) {
      case 'pendente':
        statusColor = const Color(0xFFE67E22);
        break;
      case 'em manutenção':
      case 'em manutencao':
        statusColor = const Color(0xFF2980B9);
        break;
      case 'aguardando retirada':
        statusColor = const Color(0xFF8E44AD);
        break;
      case 'concluído':
      case 'concluido':
      case 'concluida':
        statusColor = const Color(0xFF27AE60);
        break;
      default:
        statusColor = Colors.grey;
    }

    final isOrcamento = item.ordem.tipoRegistro.toLowerCase().contains('orç') || 
                        item.ordem.tipoRegistro.toLowerCase().contains('orc');

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _abrirOrdem(item.ordem.id);
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isOrcamento ? const Color(0xFF00897B).withValues(alpha: 0.1) : const Color(0xFF1565C0).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isOrcamento ? 'Orçamento (OC)' : 'Ordem Serviço (OS)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isOrcamento ? const Color(0xFF00897B) : const Color(0xFF1565C0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '#${item.ordem.id}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF7F8C8D)),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.ordem.status,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.nomeAparelho,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.person, size: 14, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(
                    item.cliente.nome,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.settings_cell, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        'CPF: ${item.cliente.cpfFormatado}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  Text(
                    item.ordem.valorCentavos != null ? formatarReais(item.ordem.valorCentavos!) : 'A definir',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: item.ordem.valorCentavos != null ? const Color(0xFF2C3E50) : Colors.grey[400],
                      fontStyle: item.ordem.valorCentavos != null ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClientesTab() {
    if (_carregandoClientes) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Pesquisa de Clientes
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              onChanged: _filtrarClientes,
              decoration: const InputDecoration(
                hintText: 'Pesquisar cliente por nome, telefone ou CPF...',
                prefixIcon: Icon(Icons.search, color: Color(0xFF1565C0)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        // Lista de Clientes
        Expanded(
          child: _clientesExibidos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.group_off_outlined, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Nenhum cliente cadastrado.', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  itemCount: _clientesExibidos.length,
                  itemBuilder: (context, index) {
                    final cliente = _clientesExibidos[index];
                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.08),
                          foregroundColor: const Color(0xFF1565C0),
                          child: Text(cliente.nome.substring(0, 1).toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(cliente.nome, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Tel: ${cliente.telefone}', style: const TextStyle(fontSize: 12)),
                            Text('CPF: ${cliente.cpfFormatado}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.grey),
                              onPressed: () => _mostrarDialogoEditarCliente(cliente),
                              tooltip: 'Editar dados',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => _excluirCliente(cliente),
                              tooltip: 'Excluir cliente',
                            ),
                          ],
                        ),
                        onTap: () => _mostrarHistoricoCliente(cliente),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
