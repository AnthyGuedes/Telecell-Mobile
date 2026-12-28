import 'dart:async';

import 'package:flutter/material.dart';
import '../dados/loja.dart';
import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';
import 'enderecos.dart';
import 'moldura.dart';
import 'pagamentos_card.dart';
import 'registros_card.dart';

class DetalhesOsPage extends StatefulWidget {
  final int ordemId;

  /// Ao lado da lista, no computador: quem fecha, troca de OS e se atualiza é ela.
  final VoidCallback? aoFechar;
  final ValueChanged<int>? aoAbrirOutra;
  final VoidCallback? aoMudar;

  const DetalhesOsPage({super.key, required this.ordemId, this.aoFechar, this.aoAbrirOutra, this.aoMudar});

  @override
  State<DetalhesOsPage> createState() => _DetalhesOsPageState();
}

class _DetalhesOsPageState extends State<DetalhesOsPage> {
  final Loja _loja = Loja();

  // Só quem travou a OS consegue mudar
  OrdemTravada? _travada;
  String? _ocupadaPor;
  Timer? _sinal;
  bool _gravando = false;
  
  OrdemComCliente? _item;
  bool _carregando = true;

  List<Pagamento> _pagamentos = [];
  Aprovacao? _aprovacao; // Último valor que o cliente aprovou
  Aprovacao? _recusa; // Último valor que o cliente recusou
  List<OrdemComCliente> _outrosConsertos = []; // Do mesmo aparelho
  List<RegistroLido> _registros = [];
  String? _senha; // Só depois de alguém tocar para ver

  SaldoOrdem get _saldo => calcularSaldo(_item!.ordem, _pagamentos);

  // Controladores para Finalização
  final _servicoController = TextEditingController();
  final _valorController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Controladores para Proposta de Orçamento
  final _propServicoController = TextEditingController();
  final _propValorController = TextEditingController();
  final _propFormKey = GlobalKey<FormState>();

  MolduraState? _moldura;
  String _servicoSalvo = '';
  String _valorSalvo = '';

  bool _temAlgoDigitado() =>
      _servicoController.text != _servicoSalvo ||
      _propServicoController.text != _servicoSalvo ||
      _valorController.text != _valorSalvo ||
      _propValorController.text != _valorSalvo;

  void _fecharTela() {
    final aoFechar = widget.aoFechar;
    aoFechar != null ? aoFechar() : Navigator.pop(context, true);
  }

  @override
  void initState() {
    super.initState();
    _moldura = Moldura.de(context)?..temAlgoDigitado = _temAlgoDigitado;
    _abrir();
    _sinal = Timer.periodic(const Duration(seconds: 20), (_) => _darSinal());
  }

  @override
  void dispose() {
    _sinal?.cancel();
    // Ao trocar de OS, a próxima já pode ter ocupado este lugar
    if (_moldura?.temAlgoDigitado == _temAlgoDigitado) _moldura?.temAlgoDigitado = null;
    _soltar();
    _servicoController.dispose();
    _valorController.dispose();
    _propServicoController.dispose();
    _propValorController.dispose();
    super.dispose();
  }

  void _preencherCampos(OrdemDeServico ordem) {
    final servico = ordem.servicoExecutado ?? '';
    final centavos = ordem.valorCentavos;
    final valor = centavos == null ? '' : formatarValor(centavos);
    _servicoSalvo = servico;
    _valorSalvo = valor;
    _servicoController.text = servico;
    _valorController.text = valor;
    _propServicoController.text = servico;
    _propValorController.text = valor;
  }

  // Trava a OS para este aparelho e mostra os dados atuais. Se outra pessoa
  // está com ela, dá para ver, mas não para mudar.
  Future<void> _abrir({bool tomar = false}) async {
    try {
      final resposta = await _loja.travar(widget.ordemId, tomar: tomar);
      if (!mounted) {
        if (resposta.travada != null) await _loja.soltarTrava(resposta.travada!);
        return;
      }
      _travada = resposta.travada;
      _ocupadaPor = resposta.ocupadaPor;
    } on RegraException catch (e) {
      if (!mounted) return;
      _travada = null;
      _mostrarSnackBar(e.motivo);
    }
    await _recarregarDados();
  }

  // Avisa o servidor que a OS continua aberta aqui. Se o aparelho dormiu e a
  // trava foi solta, trava de novo e mostra o que mudou nesse tempo.
  Future<void> _darSinal() async {
    final travada = _travada;
    if (travada == null) return;
    try {
      if (await _loja.renovarTrava(travada) || !mounted || _travada != travada) return;
      final antes = _item?.ordem;
      await _abrir();
      if (mounted && antes != null && _item!.ordem != antes) {
        _mostrarSnackBar('Esta OS mudou em outro aparelho. Confira os dados antes de salvar.');
      }
    } on RegraException {
      // Sem rede agora: o próximo sinal tenta de novo.
    }
  }

  Future<void> _soltar() async {
    final travada = _travada;
    _travada = null;
    if (travada == null) return;
    try {
      await _loja.soltarTrava(travada);
    } on RegraException {
      // Sem rede, a trava solta sozinha em 1 minuto.
    }
  }

  Future<void> _recarregarDados() async {
    try {
      final id = widget.ordemId;
      final detalhes = await _loja.detalhesDaOrdem(id);
      if (!mounted) return;
      if (detalhes == null) {
        // Dá para apagar esta OS pela lista de outros consertos do aparelho
        _mostrarSnackBar('A Ordem #$id não existe mais.');
        _fecharTela();
        return;
      }
      setState(() {
        // Registrar um pagamento não muda a OS, então não apaga o que o
        // técnico já digitou no formulário.
        if (detalhes.ordem.ordem != _item?.ordem) _preencherCampos(detalhes.ordem.ordem);
        _item = detalhes.ordem;
        _pagamentos = detalhes.pagamentos;
        _aprovacao = detalhes.aprovacao;
        _recusa = detalhes.recusa;
        _outrosConsertos = detalhes.outrosConsertos;
        _registros = detalhes.registros;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      _mostrarSnackBar('Erro ao atualizar dados: $e');
    }
  }

  // Grava, avisa e recarrega. Se uma regra da loja impedir, o aviso é o motivo.
  Future<void> _gravar(Future<void> Function(OrdemTravada os) operacao, String sucesso) async {
    final travada = _travada;
    if (travada == null || _gravando) return;
    setState(() => _gravando = true);
    var aviso = sucesso;
    var gravou = false;
    try {
      await operacao(travada);
      gravou = true;
    } on RegraException catch (e) {
      aviso = e.motivo;
    } catch (e) {
      aviso = 'Erro ao gravar: $e';
    }
    if (!mounted) return;
    // Quem perdeu a trava precisa travar de novo, e só então vê os dados.
    await (gravou ? _recarregarDados() : _abrir());
    if (!mounted) return;
    setState(() => _gravando = false);
    _mostrarSnackBar(aviso);
    if (gravou) widget.aoMudar?.call();
  }

  Future<void> _verSenha() async {
    try {
      final senha = await _loja.verSenha(_item!.ordem.id);
      if (!mounted) return;
      setState(() => _senha = senha);
      await _recarregarDados();
    } on RegraException catch (e) {
      if (mounted) _mostrarSnackBar(e.motivo);
    }
  }

  // Confirma o que o cliente aprovou, porque a aprovação não volta atrás.
  Future<bool> _clienteAprovou(String servico, int valorCentavos) async {
    final anterior = _aprovacao?.valorCentavos;
    final resposta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('O cliente aprovou?'),
        content: Text([
          'Valor: ${formatarReais(valorCentavos)}',
          if (anterior != null) 'Aprovado antes: ${formatarReais(anterior)}',
          'Serviço: $servico',
        ].join('\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cliente aprovou'),
          ),
        ],
      ),
    );
    return resposta ?? false;
  }

  // Registra a avaliação técnica e a proposta, sem mudar o status
  Future<void> _handleSalvarProposta() async {
    if (!_propFormKey.currentState!.validate()) return;
    await _gravar(
      (os) => _loja.salvarProposta(
        os,
        servico: _propServicoController.text.trim(),
        valorCentavos: lerCentavos(_propValorController.text)!,
      ),
      'Avaliação e proposta de orçamento registradas com sucesso!',
    );
  }

  // Aprova o orçamento, que vira OS com o mesmo número, e inicia a manutenção
  Future<void> _handleAprovar() async {
    if (!_propFormKey.currentState!.validate()) return;
    final id = _item!.ordem.id;
    final servico = _propServicoController.text.trim();
    final valor = lerCentavos(_propValorController.text)!;
    if (!await _clienteAprovou(servico, valor)) return;
    await _gravar(
      (os) => _loja.aprovarOrcamento(os, servico: servico, valorCentavos: valor),
      'Orçamento aprovado! Agora é a OS #$id, em manutenção.',
    );
  }

  // Recusa o orçamento, sem cobrar, e disponibiliza para retirada
  Future<void> _handleRecusar() async {
    final diagnostico = _propServicoController.text.trim();
    final valorDigitado = _propValorController.text.trim();
    final valor = lerCentavos(valorDigitado);
    if (diagnostico.isEmpty) {
      _mostrarSnackBar('Por favor, informe o diagnóstico no campo de serviço para recusar.');
      return;
    }
    if (valorDigitado.isNotEmpty && valor == null) {
      _mostrarSnackBar(valorInvalido);
      return;
    }
    await _gravar(
      (os) => _loja.recusarOrcamento(os, diagnostico: diagnostico, valorCentavos: valor),
      'Orçamento recusado! Aparelho disponível para retirada.',
    );
  }

  bool _passaDoAprovado(int valorCentavos) => precisaNovaAprovacao(
        valorCentavos: valorCentavos,
        aprovadoCentavos: _aprovacao?.valorCentavos ?? 0,
      );

  // O conserto ficou mais caro: guarda a nova aprovação e segue na bancada
  Future<void> _aprovarNovoValor() async {
    if (!_formKey.currentState!.validate()) return;
    final servico = _servicoController.text.trim();
    final valor = lerCentavos(_valorController.text)!;
    if (!_passaDoAprovado(valor)) {
      _mostrarSnackBar('Este valor já está aprovado. É só concluir o reparo.');
      return;
    }
    if (!await _clienteAprovou(servico, valor)) return;
    await _gravar(
      (os) => _loja.aprovarNovoValor(os, servico: servico, valorCentavos: valor),
      'Novo valor aprovado!',
    );
  }

  // Salva o serviço executado e valor final e disponibiliza para retirada
  Future<void> _finalizarServico() async {
    if (!_formKey.currentState!.validate()) return;
    final servico = _servicoController.text.trim();
    final valor = lerCentavos(_valorController.text)!;
    final passou = _passaDoAprovado(valor);
    if (passou && !await _clienteAprovou(servico, valor)) return;
    await _gravar(
      (os) async {
        if (passou) await _loja.aprovarNovoValor(os, servico: servico, valorCentavos: valor);
        await _loja.concluirReparo(os, servico: servico, valorCentavos: valor);
      },
      'Serviço concluído! Disponibilizado para retirada.',
    );
  }

  Future<void> _atualizarStatus(String novoStatus) async {
    // Ir para a retirada é concluir o reparo, com o serviço e o valor digitados.
    if (novoStatus == StatusOrdem.aguardandoRetirada) return _finalizarServico();
    await _gravar(
      (os) => _loja.mudarStatus(os, novoStatus),
      'Status alterado para $novoStatus',
    );
  }

  Future<void> _registrarPagamento(int valorCentavos, FormaPagamento forma) => _gravar(
        (os) => _loja.registrarPagamento(os, valorCentavos: valorCentavos, forma: forma),
        'Pagamento de ${formatarReais(valorCentavos)} registrado!',
      );

  Future<void> _excluirPagamento(Pagamento pagamento) =>
      _gravar((os) => _loja.excluirPagamento(os, pagamento), 'Pagamento excluído.');

  // Confirma entrega física do aparelho e conclui a OS
  Future<void> _confirmarEntrega() => _gravar(
        (os) => _loja.entregarAparelho(os),
        'Aparelho entregue! Serviço concluído.',
      );

  // Confirma exclusão da OS
  void _confirmarExclusao() async {
    if (_item == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Ordem'),
        content: Text('Deseja realmente apagar permanentemente a Ordem #${_item!.ordem.id} do sistema?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    final travada = _travada;
    if (confirmar == true && travada != null) {
      try {
        await _loja.excluirOrdem(travada);
        if (!mounted) return;
        _mostrarSnackBar('Ordem de serviço excluída com sucesso!');
        _fecharTela();
      } on RegraException catch (e) {
        if (!mounted) return;
        _mostrarSnackBar(e.motivo);
      } catch (e) {
        if (!mounted) return;
        _mostrarSnackBar('Erro ao excluir: $e');
      }
    }
  }

  void _mostrarSnackBar(String msg) {
    // Sem limpar a fila, o aviso de agora esperaria os anteriores sumirem.
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // Ações de Contato Simulado
  void _simularLigacao() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk, color: Colors.blue),
            SizedBox(width: 10),
            Text('Simulando Ligação'),
          ],
        ),
        content: Text('Iniciando chamada para ${_item!.cliente.nome} no número ${_item!.cliente.telefone}...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      ),
    );
  }

  void _simularWhatsApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.chat_bubble_outline, color: Color(0xFF25D366)),
            SizedBox(width: 10),
            Text('Contato WhatsApp'),
          ],
        ),
        content: Text('Abrindo conversa com ${_item!.cliente.nome} (${_item!.cliente.telefone})\n\nMensagem padrão: "Olá, sou da assistência Telecell. Sua ordem de serviço do aparelho ${_item!.nomeAparelho} foi atualizada para: ${_item!.ordem.status}"'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      ),
    );
  }

  bool _isPatternPassword(String password) {
    if (password.isEmpty) return false;
    final regExp = RegExp(r'^[0-8](\s*,\s*[0-8])*$');
    return regExp.hasMatch(password);
  }

  Widget _buildAccessoryBadge(String label, bool hasIt) {
    final activeColor = const Color(0xFF1565C0);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: hasIt ? activeColor.withValues(alpha: 0.1) : Colors.grey[200]!.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasIt ? activeColor.withValues(alpha: 0.3) : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasIt ? Icons.check_box : Icons.check_box_outline_blank,
              size: 15,
              color: hasIt ? activeColor : Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: hasIt ? activeColor : Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_item == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: Text('OS #${widget.ordemId}'),
          automaticallyImplyLeading: widget.aoFechar == null,
          actions: [if (widget.aoFechar != null) _buildFechar()],
        ),
        body: Center(
          child: _carregando
              ? const CircularProgressIndicator()
              : OutlinedButton(onPressed: _abrir, child: const Text('Tentar de Novo')),
        ),
      );
    }

    final isOrcamento = _item!.ordem.tipoRegistro.toLowerCase().contains('orç') || 
                        _item!.ordem.tipoRegistro.toLowerCase().contains('orc');

    Color statusColor;
    switch (_item!.ordem.status.toLowerCase()) {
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

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('${isOrcamento ? 'OC' : 'OS'} #${_item!.ordem.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        automaticallyImplyLeading: widget.aoFechar == null,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            color: Colors.white,
            onPressed: _podeMexer ? _confirmarExclusao : null,
            tooltip: 'Excluir serviço',
          ),
          if (widget.aoFechar != null) _buildFechar(),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: LarguraDeLeitura(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_travada == null) ...[
                    _buildAvisoDeTrava(),
                    const SizedBox(height: 16),
                  ],

                  // Stepper Visual de Status
                  _buildStepperVisual(),
                  const SizedBox(height: 18),

                  // Dados do Cliente
                  _buildClienteInfoCard(),
                  const SizedBox(height: 16),

                  // Ficha Técnica e Checklist
                  _buildTechnicalInfoCard(),
                  const SizedBox(height: 16),

                  // O que este mesmo aparelho já teve
                  if (_outrosConsertos.isNotEmpty) ...[
                    _buildOutrosConsertosCard(),
                    const SizedBox(height: 16),
                  ],

                  // Gestão de Status (Ações do Técnico)
                  if (_item!.ordem.status != 'Concluído') _soComTrava(_buildStatusActionsCard(statusColor)),
                  const SizedBox(height: 16),

                  // Pagamentos: a partir da aprovação, se houver o que pagar
                  if (_mostrarPagamentos) ...[
                    _soComTrava(PagamentosCard(
                      status: _item!.ordem.status,
                      saldo: _saldo,
                      pagamentos: _pagamentos,
                      aoRegistrar: _registrarPagamento,
                      aoExcluir: _excluirPagamento,
                    )),
                    const SizedBox(height: 16),
                  ],

                  // Área de Finalização (Reparo e Valor)
                  _soComTrava(_buildFinalizationCard()),
                  const SizedBox(height: 16),

                  // Quem fez cada coisa nesta OS
                  RegistrosCard(titulo: 'Quem Fez', registros: _registros),
                  const SizedBox(height: 30),
                ],
              )),
            ),
    );
  }

  Widget _buildFechar() => IconButton(
        icon: const Icon(Icons.close),
        color: Colors.white,
        tooltip: 'Fechar a OS',
        onPressed: () async {
          if (await _moldura?.podeSair() ?? true) _fecharTela();
        },
      );

  bool get _podeMexer => _travada != null && !_gravando;

  // Sem a trava, os botões e campos aparecem apagados e não respondem
  Widget _soComTrava(Widget cartao) => ExcludeFocus(
        excluding: !_podeMexer,
        child: IgnorePointer(
          ignoring: !_podeMexer,
          child: Opacity(opacity: _travada != null ? 1 : 0.5, child: cartao),
        ),
      );

  Widget _buildAvisoDeTrava() {
    final outro = _ocupadaPor;
    return Card(
      color: const Color(0xFFFFF3E0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              outro == null
                  ? 'Sem conexão com o servidor. Você pode ver, mas não mudar.'
                  : '$outro está com esta OS aberta. Você pode ver, mas não mudar.',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(onPressed: _abrir, child: const Text('Tentar de Novo')),
                if (outro != null && (_loja.perfil?.dono ?? false))
                  OutlinedButton(
                    onPressed: () => _abrir(tomar: true),
                    child: const Text('Liberar para Mim'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool get _mostrarPagamentos =>
      _pagamentos.isNotEmpty ||
      (_item!.ordem.status != StatusOrdem.pendente && _saldo.totalCentavos > 0);

  Widget _buildStepperVisual() {
    final statusList = ['Pendente', 'Em Manutenção', 'Aguardando Retirada', 'Concluído'];
    final currentStatus = _item!.ordem.status;
    final currentIndex = statusList.indexOf(currentStatus);

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 10.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(statusList.length, (index) {
                final isCompleted = index <= currentIndex;
                final isCurrent = index == currentIndex;
                Color bulletColor = isCompleted ? const Color(0xFF1565C0) : Colors.grey[300]!;
                if (isCurrent) {
                  bulletColor = const Color(0xFFE67E22); // Destaque para o status atual
                }

                return Row(
                  children: [
                    // Círculo
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: bulletColor,
                          child: Icon(
                            index < currentIndex ? Icons.check : (isCurrent ? Icons.play_arrow : Icons.radio_button_unchecked),
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          statusList[index],
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent ? const Color(0xFFE67E22) : (isCompleted ? const Color(0xFF1565C0) : Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClienteInfoCard() {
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
                  'Ficha do Cliente',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _item!.cliente.nome,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                      ),
                      const SizedBox(height: 4),
                      Text('CPF: ${_item!.cliente.cpfFormatado}', style: const TextStyle(fontSize: 12)),
                      Text('Telefone: ${_item!.cliente.telefone}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                // Botões de contato dinâmico
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.phone, color: Color(0xFF1565C0)),
                      onPressed: _simularLigacao,
                      tooltip: 'Ligar para cliente',
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
                      onPressed: _simularWhatsApp,
                      tooltip: 'WhatsApp',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalInfoCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.settings_cell, color: Color(0xFF1565C0)),
                    SizedBox(width: 8),
                    Text(
                      'Ficha Técnica do Celular',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _item!.ordem.tipoRegistro.toLowerCase().contains('orç')
                        ? const Color(0xFF00897B).withValues(alpha: 0.12)
                        : const Color(0xFF1565C0).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _item!.ordem.tipoRegistro,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _item!.ordem.tipoRegistro.toLowerCase().contains('orç')
                          ? const Color(0xFF00897B)
                          : const Color(0xFF1565C0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            
            // Marca/Modelo e Data
            _buildDetailRow('Aparelho:', _item!.nomeAparelho, isHighlight: true),
            const SizedBox(height: 8),
            if (_item!.aparelho.imei != null) ...[
              _buildDetailRow('IMEI:', _item!.aparelho.imei!),
              const SizedBox(height: 8),
            ],
            _buildDetailRow('CPF do Cliente:', _item!.cliente.cpfFormatado),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildDetailRow('Senha de Desbloqueio:', _senha ?? '••••••', isPass: true),
                ),
                TextButton(
                  onPressed: _senha == null ? _verSenha : () => setState(() => _senha = null),
                  child: Text(_senha == null ? 'Ver Senha' : 'Esconder'),
                ),
              ],
            ),
            if (_isPatternPassword(_senha ?? '')) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    flex: 2,
                    child: Text(
                      'Padrão Visual:',
                      style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PatternPreviewWidget(
                        patternString: _senha!,
                        size: 110,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            _buildDetailRow(
              'Data de Entrada:',
              '${_item!.ordem.dataEntrada.day.toString().padLeft(2, '0')}/${_item!.ordem.dataEntrada.month.toString().padLeft(2, '0')}/${_item!.ordem.dataEntrada.year} às ${_item!.ordem.dataEntrada.hour.toString().padLeft(2, '0')}:${_item!.ordem.dataEntrada.minute.toString().padLeft(2, '0')}',
            ),
            const Divider(height: 24),
            
            // Checklist Físico
            const Text(
              'Estado do Aparelho:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildCheckBadge('Display', _item!.ordem.checkDisplay),
                const SizedBox(width: 12),
                _buildCheckBadge('Touchscreen', _item!.ordem.checkTouch),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Acessórios Deixados:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildAccessoryBadge('Chip', _item!.ordem.deixouChip),
                const SizedBox(width: 8),
                _buildAccessoryBadge('Película', _item!.ordem.deixouPelicula),
                const SizedBox(width: 8),
                _buildAccessoryBadge('Capinha', _item!.ordem.deixouCapinha),
              ],
            ),
            const Divider(height: 24),

            // Defeito relatado
            const Text(
              'Defeito / Problema Relatado:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Text(
                _item!.ordem.problemaRelatado,
                style: const TextStyle(fontSize: 13, color: Color(0xFF2C3E50), height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutrosConsertosCard() {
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
                Expanded(
                  child: Text(
                    'Outros Consertos deste Aparelho',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                ),
              ],
            ),
            for (final outro in _outrosConsertos) _buildOutroConserto(outro),
          ],
        ),
      ),
    );
  }

  Widget _buildOutroConserto(OrdemComCliente outro) {
    final ordem = outro.ordem;
    final servico = ordem.servicoExecutado ?? '';
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(
        '#${ordem.id} • ${ordem.dataCurta} • ${ordem.status}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
      ),
      subtitle: Text(
        servico.isEmpty ? ordem.problemaRelatado : servico,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final aoAbrirOutra = widget.aoAbrirOutra;
        if (aoAbrirOutra != null) return aoAbrirOutra(ordem.id);
        // A outra tela pode voltar a esta OS, então a trava não fica com as duas
        await _soltar();
        if (!mounted) return;
        await Navigator.pushNamed(context, Enderecos.os(ordem.id));
        if (mounted) await _abrir();
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false, bool isPass = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            padding: isPass ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3) : null,
            decoration: isPass
                ? BoxDecoration(
                    color: const Color(0xFFFFF9C4), // Destaque amarelado para senha
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFBC02D).withValues(alpha: 0.5)),
                  )
                : null,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: (isHighlight || isPass) ? FontWeight.bold : FontWeight.normal,
                color: isPass ? const Color(0xFFF57F17) : const Color(0xFF2C3E50),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckBadge(String label, bool isOk) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: isOk ? const Color(0xFF27AE60).withValues(alpha: 0.1) : Colors.redAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isOk ? const Color(0xFF27AE60).withValues(alpha: 0.3) : Colors.redAccent.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOk ? Icons.check_circle_outline : Icons.error_outline,
              size: 16,
              color: isOk ? const Color(0xFF27AE60) : Colors.redAccent,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$label: ${isOk ? 'OK' : 'DEFEITO'}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isOk ? const Color(0xFF27AE60) : Colors.redAccent,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusActionsCard(Color statusColor) {
    final statusList = ['Pendente', 'Em Manutenção', 'Aguardando Retirada'];
    final current = _item!.ordem.status;

    // Motivo de cada mudança proibida; vazio quando a mudança é permitida
    final impedimentos = {
      for (final st in statusList)
        if (st != current)
          st: impedimentoParaMudarStatus(tipo: _item!.ordem.tipoRegistro, atual: current, novo: st),
    };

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
                Icon(Icons.cached, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Atualizar Status do Serviço',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: statusList.map((st) {
                  final isSelected = current == st;
                  final isBlocked = impedimentos[st] != null;
                  Color activeColor;
                  switch (st) {
                    case 'Pendente':
                      activeColor = const Color(0xFFE67E22);
                      break;
                    case 'Em Manutenção':
                      activeColor = const Color(0xFF2980B9);
                      break;
                    case 'Aguardando Retirada':
                      activeColor = const Color(0xFF8E44AD);
                      break;
                    default:
                      activeColor = Colors.grey;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        st,
                        style: TextStyle(
                          color: isSelected ? Colors.white : (isBlocked ? Colors.grey : Colors.black87),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: isBlocked
                          ? null
                          : (selected) {
                              if (selected) {
                                _atualizarStatus(st);
                              }
                            },
                      selectedColor: activeColor,
                      backgroundColor: const Color(0xFFF1F3F5),
                      checkmarkColor: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
            if (!impedimentos.containsValue(null)) ...[
              const SizedBox(height: 8),
              Text(
                impedimentos.values.first!,
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // O orçamento recusado não é cobrado, mas o valor orçado continua à vista
  List<Widget> _buildValorRecusado() {
    final orcado = _recusa?.valorCentavos;
    if (_item!.ordem.tipoRegistro == TipoRegistro.os || orcado == null) return const [];
    return [
      const SizedBox(height: 8),
      _buildDetailRow('Valor Orçado (recusado):', formatarReais(orcado)),
    ];
  }

  Widget _buildFinalizationCard() {
    final status = _item!.ordem.status;
    final valorOrdem = formatarReais(_saldo.totalCentavos);

    if (status == 'Concluído') {
      return Card(
        color: const Color(0xFFE8F5E9), // Fundo verde leve
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF81C784), width: 1),
        ),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.verified, color: Color(0xFF2E7D32)),
                  SizedBox(width: 8),
                  Text(
                    'Serviço Concluído e Entregue',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                  ),
                ],
              ),
              const Divider(height: 20, color: Color(0xFF81C784)),
              _buildDetailRow(
                'Serviço Realizado:',
                _item!.ordem.servicoExecutado ?? 'Nenhum serviço registrado',
                isHighlight: true,
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Valor Cobrado:', valorOrdem, isHighlight: true),
              ..._buildValorRecusado(),
            ],
          ),
        ),
      );
    }

    if (status == 'Aguardando Retirada') {
      final impedimento = impedimentoParaEntregar(status: status, saldo: _saldo);

      return Card(
        color: const Color(0xFFF3E5F5), // Fundo roxo leve premium
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFB39DDB), width: 1),
        ),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.mark_as_unread, color: Color(0xFF7B1FA2)),
                  SizedBox(width: 8),
                  Text(
                    'Aparelho Aguardando Retirada',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF7B1FA2)),
                  ),
                ],
              ),
              const Divider(height: 20, color: Color(0xFFB39DDB)),
              _buildDetailRow(
                'Serviço/Diagnóstico:',
                _item!.ordem.servicoExecutado ?? 'Não detalhado',
                isHighlight: true,
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Valor Cobrado:', valorOrdem, isHighlight: true),
              ..._buildValorRecusado(),
              const SizedBox(height: 20),
              if (impedimento != null) ...[
                Text(
                  impedimento,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFD35400)),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: impedimento == null ? _confirmarEntrega : null,
                  icon: const Icon(Icons.delivery_dining, size: 22),
                  label: const Text(
                    'Confirmar Entrega',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E44AD),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (status == 'Pendente') {
      final temPropostaSalva = _item!.ordem.servicoExecutado != null && 
                              _item!.ordem.servicoExecutado!.isNotEmpty;

      return Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFFFCC80), width: 1), // Borda laranja leve
        ),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _propFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.analytics_outlined, color: Color(0xFFE67E22)),
                    SizedBox(width: 8),
                    Text(
                      'Avaliação e Proposta de Orçamento',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Mensagem de Confirmação de Proposta Registrada
                if (temPropostaSalva) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0), // Laranja leve premium
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB74D), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.check_circle, color: Color(0xFFE67E22), size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Proposta Registrada com Sucesso!',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE67E22),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Diagnóstico/Serviço: ${_item!.ordem.servicoExecutado}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Valor Proposto: $valorOrdem',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Diagnóstico / Serviço Proposto
                TextFormField(
                  controller: _propServicoController,
                  decoration: const InputDecoration(
                    labelText: 'Diagnóstico Técnico / Serviço Proposto',
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Ex: Troca de tela frontal e conector de carga...',
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Informe o diagnóstico/serviço proposto' : null,
                ),
                const SizedBox(height: 14),

                // Valor Proposto
                TextFormField(
                  controller: _propValorController,
                  decoration: const InputDecoration(
                    labelText: 'Valor do Orçamento (R\$)',
                    prefixIcon: Icon(Icons.sell),
                    hintText: '0,00',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe o valor proposto';
                    return lerCentavos(v) == null ? valorInvalido : null;
                  },
                ),
                const SizedBox(height: 20),

                // Botão de Registrar/Salvar Proposta
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: _handleSalvarProposta,
                    icon: const Icon(Icons.save, size: 20),
                    label: const Text(
                      'Registrar / Salvar Proposta',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE67E22), // Laranja
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _handleRecusar,
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text(
                          'Recusar',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleAprovar,
                        icon: const Icon(Icons.play_circle_outline, size: 18),
                        label: const Text(
                          'Aprovar e Iniciar',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27AE60),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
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

    // Default or Em Manutenção
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.build_circle_outlined, color: Color(0xFF2980B9)),
                  SizedBox(width: 8),
                  Text(
                    'Finalização e Faturamento de Conserto',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Serviço Executado
              TextFormField(
                controller: _servicoController,
                decoration: const InputDecoration(
                  labelText: 'Serviço Executado / Reparo Realizado',
                  prefixIcon: Icon(Icons.build_circle),
                  hintText: 'Descreva a solução efetuada...',
                ),
                validator: (v) => v == null || v.isEmpty ? 'Informe o serviço executado para finalizar' : null,
              ),
              const SizedBox(height: 14),

              // Valor Cobrado
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor Final Cobrado (R\$)',
                  prefixIcon: Icon(Icons.payments),
                  hintText: '0,00',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Informe o valor cobrado';
                  return lerCentavos(v) == null ? valorInvalido : null;
                },
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                'Valor Aprovado:',
                _aprovacao == null ? 'Sem registro' : formatarReais(_aprovacao!.valorCentavos ?? 0),
                isHighlight: true,
              ),
              const SizedBox(height: 14),

              // Nova aprovação durante o conserto
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: _aprovarNovoValor,
                  icon: const Icon(Icons.how_to_reg, size: 20),
                  label: const Text(
                    'Cliente Aprovou Valor Maior',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2980B9),
                    side: const BorderSide(color: Color(0xFF2980B9)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Botão Finalizar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _finalizarServico,
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text(
                    'Concluir Reparo (Disponibilizar para Retirada)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2980B9),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PatternPreviewWidget extends StatelessWidget {
  final String patternString;
  final double size;

  const PatternPreviewWidget({
    super.key,
    required this.patternString,
    this.size = 120.0,
  });

  List<int> _parsePattern() {
    if (patternString.isEmpty) return [];
    return patternString
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .where((e) => e != null && e >= 0 && e < 9)
        .cast<int>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final points = _parsePattern();

    if (points.isEmpty) {
      return const Text(
        'Nenhum padrão cadastrado',
        style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: CustomPaint(
        painter: _PatternPainter(points: points),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final List<int> points;

  _PatternPainter({required this.points});

  Offset _getOffset(int index, Size size) {
    double stepX = size.width / 4;
    double stepY = size.height / 4;
    int row = index ~/ 3;
    int col = index % 3;
    return Offset(stepX * (col + 1), stepY * (row + 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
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

    final dotPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.fill;

    final activeDotPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 9; i++) {
      Offset pos = _getOffset(i, size);
      bool isActive = points.contains(i);
      
      canvas.drawCircle(pos, isActive ? 6.0 : 4.0, isActive ? activeDotPaint : dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}
