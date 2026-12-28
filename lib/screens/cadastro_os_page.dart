import 'package:flutter/material.dart';
import '../dados/loja.dart';
import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';
import '../regras/identificacao.dart';
import 'enderecos.dart';
import 'moldura.dart';

class CadastroOsPage extends StatefulWidget {
  final String tipo; // 'OS' ou 'Orçamento'

  const CadastroOsPage({super.key, this.tipo = 'OS'});

  @override
  State<CadastroOsPage> createState() => _CadastroOsPageState();
}

class _CadastroOsPageState extends State<CadastroOsPage> {
  final Loja _loja = Loja();
  final _formKey = GlobalKey<FormState>();

  // O campo do modelo guarda o próprio texto, e a chave o mantém se a janela
  // mudar de tamanho
  final _chaveDaFicha = GlobalKey();

  // Controladores do Formulário
  late String _tipoRegistro = widget.tipo; // 'OS' ou 'Orçamento'
  Cliente? _clienteSelecionado;

  // A última OS de cada aparelho do cliente, da mais nova para a mais antiga
  List<OrdemComCliente> _aparelhosDoCliente = [];
  OrdemComCliente? _aparelhoEscolhido; // Vazio quando o aparelho é novo
  bool _outroAparelho = false;

  bool get _faltaEscolher =>
      _aparelhosDoCliente.isNotEmpty && _aparelhoEscolhido == null && !_outroAparelho;

  // Dados de um aparelho novo
  String _modelo = '';
  final _corController = TextEditingController();
  String _armazenamento = '128GB';
  final _imeiController = TextEditingController();

  final _senhaController = TextEditingController();
  final _problemaController = TextEditingController();

  // Novos controladores para detalhamento da OS direta
  final _servicoPrevistoController = TextEditingController();
  final _valorPrevistoController = TextEditingController();
  
  bool _displayOk = true;
  bool _touchOk = true;

  // Novos campos de Acessórios
  bool _chipOk = false;
  bool _peliculaOk = false;
  bool _capinhaOk = false;

  // Entre o toque e a resposta do servidor, outro toque criaria outra OS
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    Moldura.de(context)?.temAlgoDigitado = () =>
        _clienteSelecionado != null ||
        _modelo.isNotEmpty ||
        [
          _corController,
          _imeiController,
          _senhaController,
          _problemaController,
          _servicoPrevistoController,
          _valorPrevistoController,
        ].any((campo) => campo.text.isNotEmpty);
  }

  @override
  void dispose() {
    _corController.dispose();
    _imeiController.dispose();
    _senhaController.dispose();
    _problemaController.dispose();
    _servicoPrevistoController.dispose();
    _valorPrevistoController.dispose();
    super.dispose();
  }

  Future<void> _carregarAparelhos(Cliente cliente) async {
    try {
      final ordens = await _loja.listarOrdensComCliente(clienteId: cliente.id);
      if (!mounted || _clienteSelecionado != cliente) return;
      final vistos = <int>{};
      setState(() {
        _aparelhosDoCliente = ordens.where((o) => vistos.add(o.aparelho.id)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao buscar os aparelhos do cliente: $e')),
      );
    }
  }

  // Um aparelho que já veio traz os acessórios da última OS dele. A senha de
  // então fica no servidor, que a repete se o campo continuar vazio
  void _escolherAparelho(OrdemComCliente ultima) {
    final ordem = ultima.ordem;
    setState(() {
      _aparelhoEscolhido = ultima;
      _outroAparelho = false;
      _imeiController.clear();
      _senhaController.clear();
      _displayOk = ordem.checkDisplay;
      _touchOk = ordem.checkTouch;
      _chipOk = ordem.deixouChip;
      _peliculaOk = ordem.deixouPelicula;
      _capinhaOk = ordem.deixouCapinha;
    });
  }

  // O que veio de um aparelho não pode ficar para o próximo
  void _desfazerEscolha() {
    if (_aparelhoEscolhido == null) return;
    _aparelhoEscolhido = null;
    _imeiController.clear();
    _senhaController.clear();
    _displayOk = _touchOk = true;
    _chipOk = _peliculaOk = _capinhaOk = false;
  }

  // Modelos já usados que combinam com o que está sendo digitado
  Future<Iterable<String>> _sugerirModelos(TextEditingValue digitado) async {
    final chave = chaveModelo(digitado.text);
    if (chave.isEmpty) return const [];
    try {
      return (await _loja.listarModelos())
          .where((modelo) => modelo != digitado.text && chaveModelo(modelo).contains(chave));
    } on RegraException {
      return const []; // Sem sugestão, dá para digitar o modelo inteiro
    }
  }

  // Abre o bottom sheet para selecionar ou cadastrar cliente
  void _abrirSelecaoCliente() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _SelectorClienteSheet(
          loja: _loja,
          onClienteSelecionado: (cliente) {
            setState(() {
              _clienteSelecionado = cliente;
              _aparelhosDoCliente = [];
              _outroAparelho = false;
              _desfazerEscolha();
            });
            _carregarAparelhos(cliente);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _salvarOS() async {
    if (_salvando) return;
    if (_clienteSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione um cliente para vincular o serviço!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_faltaEscolher) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escolha o aparelho ou toque em "Outro aparelho".'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final ficha = _aparelhoEscolhido?.aparelho;
      final direta = _tipoRegistro == 'OS';
      final senha = _senhaController.text.trim();

      setState(() => _salvando = true);
      try {
        await _loja.inserirOrdem(
          tipo: _tipoRegistro,
          clienteId: _clienteSelecionado!.id,
          aparelhoId: ficha?.id,
          modelo: _modelo,
          cor: _corController.text,
          armazenamento: _armazenamento,
          imei: lerImei(_imeiController.text),
          senha: senha.isEmpty ? null : senha,
          checkDisplay: _displayOk,
          checkTouch: _touchOk,
          deixouChip: _chipOk,
          deixouPelicula: _peliculaOk,
          deixouCapinha: _capinhaOk,
          problema: _problemaController.text,
          servico: direta ? _servicoPrevistoController.text : null,
          valorCentavos: direta ? lerCentavos(_valorPrevistoController.text)! : null,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_tipoRegistro == 'OS' ? 'Ordem de Serviço' : 'Orçamento'} salvo com sucesso!'),
            backgroundColor: const Color(0xFF27AE60),
          ),
        );
        if (ehComputador(context)) {
          irPara(context, Enderecos.painel);
        } else {
          Navigator.pop(context, true); // Retorna com sinal de sucesso
        }
      } on RegraException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.motivo)));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar no banco de dados: $e')),
        );
      } finally {
        if (mounted) setState(() => _salvando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final computador = ehComputador(context);

    final doAparelho = [
      // Seleção de Cliente
      _buildClienteSelectorSection(),

      // Aparelhos que este cliente já trouxe
      if (_aparelhosDoCliente.isNotEmpty) ...[
        const SizedBox(height: 16),
        _buildEscolhaDoAparelho(),
      ],

      const SizedBox(height: 16),

      // Ficha Técnica do Aparelho (Marca, Cor, Senha, CPF do Cliente)
      if (!_faltaEscolher) ...[
        KeyedSubtree(key: _chaveDaFicha, child: _buildTechnicalSpecsSection()),
        const SizedBox(height: 16),
      ],

      // Detalhamento de Serviço contratado direto (Apenas para OS)
      if (_tipoRegistro == 'OS') ...[
        _buildDetalhamentoServicoCard(),
        const SizedBox(height: 16),
      ],
    ];

    final daEntrada = [
      // Checklist de Entrada Físico e Acessórios
      _buildChecklistSection(),
      const SizedBox(height: 16),

      // Relato do Problema
      _buildProblemaSection(),
      const SizedBox(height: 24),

      // Botão de Salvar
      SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _salvando ? null : _salvarOS,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            _tipoRegistro == 'OS' ? 'Cadastrar Entrada de Serviço' : 'Registrar Orçamento',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
        ),
      ),
      const SizedBox(height: 30),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          _tipoRegistro == 'OS' ? 'Abertura de OS' : 'Criar Orçamento',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1565C0),
        automaticallyImplyLeading: !computador,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: LarguraDeLeitura(
              maxima: 1200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Toggle Tipo de Registro
                  _buildTipoRegistroToggle(),
                  const SizedBox(height: 16),
                  if (computador)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(children: doAparelho)),
                        const SizedBox(width: 16),
                        Expanded(child: Column(children: daEntrada)),
                      ],
                    )
                  else ...[...doAparelho, ...daEntrada],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipoRegistroToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _tipoRegistro = 'OS'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _tipoRegistro == 'OS' ? const Color(0xFF1565C0) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Serviço Imediato (OS)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _tipoRegistro == 'OS' ? Colors.white : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _tipoRegistro = 'Orçamento'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _tipoRegistro == 'Orçamento' ? const Color(0xFF00897B) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Orçamento (OC)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _tipoRegistro == 'Orçamento' ? Colors.white : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClienteSelectorSection() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Identificação do Cliente',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _abrirSelecaoCliente,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _clienteSelecionado == null
                          ? Text(
                              'Selecionar Cliente...',
                              style: TextStyle(color: Colors.grey[600], fontSize: 15),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _clienteSelecionado!.nome,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'CPF: ${_clienteSelecionado!.cpfFormatado} • Tel: ${_clienteSelecionado!.telefone}',
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                )
                              ],
                            ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Color(0xFF1565C0), size: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEscolhaDoAparelho() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.history, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Qual Aparelho?',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final ultima in _aparelhosDoCliente)
              _buildOpcaoDeAparelho(
                titulo: ultima.nomeAparelho,
                detalhe: 'Última entrada: ${ultima.ordem.dataCurta} • ${ultima.ordem.problemaRelatado}',
                escolhido: _aparelhoEscolhido?.aparelho.id == ultima.aparelho.id,
                aoTocar: () => _escolherAparelho(ultima),
              ),
            _buildOpcaoDeAparelho(
              titulo: 'Outro aparelho',
              escolhido: _outroAparelho,
              aoTocar: () => setState(() {
                _desfazerEscolha();
                _outroAparelho = true;
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcaoDeAparelho({
    required String titulo,
    String? detalhe,
    required bool escolhido,
    required VoidCallback aoTocar,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      selected: escolhido,
      leading: Icon(escolhido ? Icons.radio_button_checked : Icons.radio_button_off),
      title: Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      subtitle: detalhe == null
          ? null
          : Text(detalhe, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
      onTap: aoTocar,
    );
  }

  Widget _buildDetalhamentoServicoCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.assignment_turned_in, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Detalhamento do Serviço (OS)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Informe as peças a serem trocadas e o valor pré-acordado com o cliente',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _servicoPrevistoController,
              decoration: const InputDecoration(
                labelText: 'Peças a serem Trocadas / Serviço Contratado',
                prefixIcon: Icon(Icons.build_circle_outlined),
                hintText: 'Ex: Troca de bateria e conector de carga...',
              ),
              validator: (v) {
                if (_tipoRegistro == 'OS' && (v == null || v.isEmpty)) {
                  return 'Informe o serviço a ser realizado na OS';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _valorPrevistoController,
              decoration: const InputDecoration(
                labelText: 'Valor Pré-Acordado (R\$)',
                prefixIcon: Icon(Icons.payments_outlined),
                hintText: '0,00',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (_tipoRegistro == 'OS') {
                  if (v == null || v.isEmpty) return 'Informe o valor do serviço';
                  if (lerCentavos(v) == null) return valorInvalido;
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalSpecsSection() {
    final armOptions = ['32GB', '64GB', '128GB', '256GB', '512GB', '1TB', 'N/A'];
    final ficha = _aparelhoEscolhido?.aparelho;

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.settings_cell, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Ficha Técnica do Aparelho',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Quem já tem ficha não muda de modelo aqui. No aparelho novo,
            // Marca/Modelo e Cor ficam na mesma linha
            if (ficha != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.phone_iphone, color: Color(0xFF1565C0)),
                title: Text(ficha.nome, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                subtitle: ficha.imei == null ? null : Text('IMEI: ${ficha.imei}'),
              )
            else Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Autocomplete<String>(
                    initialValue: TextEditingValue(text: _modelo),
                    optionsBuilder: _sugerirModelos,
                    onSelected: (modelo) => _modelo = modelo,
                    // A tecla Enter não escolhe a sugestão: ela trocaria um
                    // "iPhone 13" digitado por "iPhone 13 Pro".
                    fieldViewBuilder: (context, controller, foco, _) => TextFormField(
                      controller: controller,
                      focusNode: foco,
                      onChanged: (v) => _modelo = v,
                      decoration: const InputDecoration(
                        labelText: 'Modelo (ex: iPhone 13)',
                        prefixIcon: Icon(Icons.phone_iphone),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'O modelo é obrigatório' : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _corController,
                    decoration: const InputDecoration(
                      labelText: 'Cor (ex: Azul, Preto)',
                      prefixIcon: Icon(Icons.palette_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Cor é obrigatória' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row para Armazenamento e Senha
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ficha == null) ...[
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _armazenamento,
                      decoration: const InputDecoration(
                        labelText: 'Armazenamento',
                        prefixIcon: Icon(Icons.storage),
                      ),
                      items: armOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _armazenamento = val;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 4,
                  child: TextFormField(
                    controller: _senhaController,
                    decoration: InputDecoration(
                      labelText: 'Senha Desbloqueio',
                      prefixIcon: const Icon(Icons.password),
                      hintText: 'Senha ou padrão',
                      helperText: ficha == null ? null : 'Vazio: usa a senha da última vez',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.gesture, color: Color(0xFF1565C0)),
                        onPressed: () async {
                          final String? pattern = await showDialog<String>(
                            context: context,
                            builder: (context) => const PatternLockDialog(),
                          );
                          if (pattern != null) {
                            setState(() {
                              _senhaController.text = pattern;
                            });
                          }
                        },
                        tooltip: 'Desenhar padrão',
                      ),
                    ),
                    validator: (v) => ficha == null && (v == null || v.trim().isEmpty) ? 'Informe a senha' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (ficha?.imei == null) ...[
              TextFormField(
                controller: _imeiController,
                decoration: const InputDecoration(
                  labelText: 'IMEI (opcional)',
                  prefixIcon: Icon(Icons.qr_code),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty || lerImei(v) != null ? null : imeiInvalido,
              ),
              const SizedBox(height: 14),
            ],

            // CPF do Cliente
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.badge, color: Color(0xFF1565C0)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Identificação do Serviço (CPF do Cliente)',
                          style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _clienteSelecionado != null ? _clienteSelecionado!.cpfFormatado : 'Selecione um cliente para carregar o CPF',
                          style: TextStyle(
                            fontSize: 14, 
                            fontWeight: FontWeight.bold,
                            color: _clienteSelecionado != null ? const Color(0xFF2C3E50) : Colors.grey[400],
                            fontStyle: _clienteSelecionado != null ? FontStyle.normal : FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_clienteSelecionado != null)
                    const Icon(Icons.check_circle, color: Color(0xFF27AE60), size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistSection() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.checklist, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Checklist Física e Acessórios',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Indique o estado físico das peças e acessórios deixados',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            const SizedBox(height: 14),
            
            // Título Peças
            Text('ESTADO DO APARELHO:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 0.5)),
            const SizedBox(height: 8),
            
            // Switch Display
            _buildChecklistItem(
              'Display (Imagem)',
              'Imagem está nítida e sem listras',
              _displayOk,
              (v) => setState(() => _displayOk = v),
            ),
            const Divider(height: 18),
            
            // Switch Touch
            _buildChecklistItem(
              'Touch (Toque)',
              'Tela sensível ao toque responde perfeitamente',
              _touchOk,
              (v) => setState(() => _touchOk = v),
            ),
            
            const Divider(height: 24, thickness: 1.2),
            
            // Título Acessórios
            Text('ACESSÓRIOS DEIXADOS:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 0.5)),
            const SizedBox(height: 10),

            // Switch Chip
            _buildChecklistItem(
              'Deixou com Chip?',
              'O cartão SIM foi mantido no aparelho',
              _chipOk,
              (v) => setState(() => _chipOk = v),
              isAccessory: true,
            ),
            const Divider(height: 18),

            // Switch Película
            _buildChecklistItem(
              'Deixou com Película?',
              'O smartphone possui película protetora',
              _peliculaOk,
              (v) => setState(() => _peliculaOk = v),
              isAccessory: true,
            ),
            const Divider(height: 18),

            // Switch Capinha
            _buildChecklistItem(
              'Deixou com Capinha?',
              'A capa de proteção foi recebida',
              _capinhaOk,
              (v) => setState(() => _capinhaOk = v),
              isAccessory: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem(String title, String desc, bool value, ValueChanged<bool> onChanged, {bool isAccessory = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Text(
              isAccessory 
                ? (value ? 'SIM' : 'NÃO')
                : (value ? 'OK' : 'DANIFICADO'),
              style: TextStyle(
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                color: value 
                    ? (isAccessory ? const Color(0xFF1565C0) : const Color(0xFF27AE60)) 
                    : (isAccessory ? Colors.grey[600] : Colors.redAccent),
              ),
            ),
            const SizedBox(width: 6),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: isAccessory ? const Color(0xFF1565C0) : const Color(0xFF27AE60),
              activeTrackColor: isAccessory ? const Color(0xFF1565C0).withValues(alpha: 0.2) : const Color(0xFF27AE60).withValues(alpha: 0.2),
              inactiveThumbColor: isAccessory ? Colors.grey[400] : Colors.redAccent,
              inactiveTrackColor: isAccessory ? Colors.grey[300] : Colors.redAccent.withValues(alpha: 0.2),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProblemaSection() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.report_problem_outlined, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Relato do Problema / Defeito',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _problemaController,
              decoration: const InputDecoration(
                hintText: 'Descreva os problemas observados ou relatados pelo cliente (Ex: Celular caiu na água, tela trincada, não carrega)...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              validator: (v) => v == null || v.isEmpty ? 'Relatar o problema é essencial para a manutenção' : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pergunta antes de trocar o que foi digitado pelo cadastro que já usa o CPF:
/// um número errado pode cair no cadastro de outra pessoa.
Future<bool> usarCadastroExistente(BuildContext context, Cliente cliente) async {
  final usar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('CPF já cadastrado'),
      content: Text(
        'O CPF ${cliente.cpfFormatado} é de ${cliente.nome}, telefone ${cliente.telefone}.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Corrigir CPF', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Abrir Cadastro'),
        ),
      ],
    ),
  );
  return usar == true;
}

// Bottom Sheet customizada para busca e cadastro rápido de clientes
class _SelectorClienteSheet extends StatefulWidget {
  final Loja loja;
  final ValueChanged<Cliente> onClienteSelecionado;

  const _SelectorClienteSheet({required this.loja, required this.onClienteSelecionado});

  @override
  State<_SelectorClienteSheet> createState() => _SelectorClienteSheetState();
}

class _SelectorClienteSheetState extends State<_SelectorClienteSheet> {
  final _searchController = TextEditingController();
  List<Cliente> _clientes = [];
  List<Cliente> _filtrados = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _buscarClientes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _buscarClientes() async {
    setState(() => _carregando = true);
    try {
      final list = await widget.loja.listarClientes();
      if (!mounted) return;
      setState(() {
        _clientes = list;
        _filtrar( _searchController.text );
        _carregando = false;
      });
    } catch (e) {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _filtrar(String query) {
    if (query.isEmpty) {
      setState(() {
        _filtrados = List.from(_clientes);
      });
    } else {
      final lower = query.toLowerCase();
      setState(() {
        _filtrados = _clientes.where((c) {
          return c.nome.toLowerCase().contains(lower) || 
                 c.cpf.toLowerCase().contains(normalizarCpf(lower)) || 
                 c.telefone.toLowerCase().contains(lower);
        }).toList();
      });
    }
  }

  // Formulário rápido para cadastro de cliente dentro do bottom sheet
  void _mostrarCadastroRapidoCliente() {
    final nomeController = TextEditingController();
    final cpfController = TextEditingController();
    final telefoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Cadastro Rápido'),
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
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: telefoneController,
                    decoration: const InputDecoration(labelText: 'Telefone', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Telefone é obrigatório' : null,
                  ),
                  const SizedBox(height: 10),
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
                  try {
                    var cliente = await widget.loja.buscarClientePorCpf(cpfController.text);
                    if (!context.mounted) return;
                    if (cliente != null) {
                      if (!await usarCadastroExistente(context, cliente)) return;
                    } else {
                      await widget.loja.inserirCliente(
                        nome: nomeController.text,
                        telefone: telefoneController.text,
                        cpf: cpfController.text,
                      );
                      cliente = await widget.loja.buscarClientePorCpf(cpfController.text);
                    }
                    if (!context.mounted) return;
                    Navigator.pop(context); // fecha dialog
                    widget.onClienteSelecionado(cliente!); // retorna e pré-seleciona!
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao salvar cliente: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
              child: const Text('Salvar e Selecionar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F7FA),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Barra de arrasto superior
          const SizedBox(height: 12),
          Container(
            width: 45,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 14),
          
          // Título e Botão Adicionar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vincular Cliente',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                TextButton.icon(
                  onPressed: _mostrarCadastroRapidoCliente,
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: const Text('Criar Novo', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF1565C0)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Barra de busca
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filtrar,
                decoration: const InputDecoration(
                  hintText: 'Procurar por nome ou CPF...',
                  prefixIcon: Icon(Icons.search, color: Color(0xFF1565C0)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),

          // Lista de resultados
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _filtrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 48, color: Colors.grey[300]),
                            const SizedBox(height: 8),
                            Text('Nenhum cliente cadastrado.', style: TextStyle(color: Colors.grey[500])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        itemCount: _filtrados.length,
                        itemBuilder: (context, index) {
                          final c = _filtrados[index];
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF1565C0).withValues(alpha: 0.08),
                                child: const Icon(Icons.person, color: Color(0xFF1565C0)),
                              ),
                              title: Text(c.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Tel: ${c.telefone} • CPF: ${c.cpfFormatado}', style: const TextStyle(fontSize: 12)),
                              onTap: () => widget.onClienteSelecionado(c),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class PatternLockDialog extends StatefulWidget {
  const PatternLockDialog({super.key});

  @override
  State<PatternLockDialog> createState() => _PatternLockDialogState();
}

class _PatternLockDialogState extends State<PatternLockDialog> {
  final List<int> _selectedPoints = [];
  Offset? _currentTouchPosition;

  Offset _getOffset(int index, Size size) {
    double stepX = size.width / 4;
    double stepY = size.height / 4;
    int row = index ~/ 3;
    int col = index % 3;
    return Offset(stepX * (col + 1), stepY * (row + 1));
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    final Offset localPos = details.localPosition;
    setState(() {
      _currentTouchPosition = localPos;
    });

    for (int i = 0; i < 9; i++) {
      final Offset pointPos = _getOffset(i, size);
      final double distance = (localPos - pointPos).distance;
      if (distance < 24.0) { // Raio de tolerância de 24 pixels
        if (!_selectedPoints.contains(i)) {
          setState(() {
            _selectedPoints.add(i);
          });
        }
      }
    }
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _currentTouchPosition = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.gesture, color: Color(0xFF1565C0)),
          SizedBox(width: 8),
          Text('Desenhar Padrão'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Arraste o dedo conectando os pontos para definir a senha do celular do cliente.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: GestureDetector(
              onPanUpdate: (d) => _onPanUpdate(d, const Size(240, 240)),
              onPanEnd: _onPanEnd,
              child: CustomPaint(
                painter: _PatternCapturePainter(
                  points: _selectedPoints,
                  currentPos: _currentTouchPosition,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedPoints.clear();
                    _currentTouchPosition = null;
                  });
                },
                child: const Text('Limpar', style: TextStyle(color: Colors.redAccent)),
              ),
              Text(
                'Seq: ${_selectedPoints.join(' - ')}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
            ],
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: _selectedPoints.isEmpty
              ? null
              : () => Navigator.pop(context, _selectedPoints.join(',')),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
          ),
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}

class _PatternCapturePainter extends CustomPainter {
  final List<int> points;
  final Offset? currentPos;

  _PatternCapturePainter({required this.points, required this.currentPos});

  Offset _getOffset(int index, Size size) {
    double stepX = size.width / 4;
    double stepY = size.height / 4;
    int row = index ~/ 3;
    int col = index % 3;
    return Offset(stepX * (col + 1), stepY * (row + 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Desenha conexões
    final linePaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    if (points.length > 1) {
      Path path = Path();
      Offset start = _getOffset(points.first, size);
      path.moveTo(start.dx, start.dy);

      for (int i = 1; i < points.length; i++) {
        Offset next = _getOffset(points[i], size);
        path.lineTo(next.dx, next.dy);
      }
      canvas.drawPath(path, linePaint);
    }

    // Linha temporária
    if (points.isNotEmpty && currentPos != null) {
      Offset lastPoint = _getOffset(points.last, size);
      canvas.drawLine(lastPoint, currentPos!, linePaint..color = const Color(0xFF1565C0).withValues(alpha: 0.5));
    }

    // 2. Desenha nós
    final dotPaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.fill;

    final activeDotPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 9; i++) {
      Offset pos = _getOffset(i, size);
      bool isActive = points.contains(i);
      
      canvas.drawCircle(pos, isActive ? 8.0 : 6.0, isActive ? activeDotPaint : dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternCapturePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.currentPos != currentPos;
  }
}
