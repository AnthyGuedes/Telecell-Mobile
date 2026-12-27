import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';

/// Quanto a OS custa, o que já foi pago e o que falta.
///
/// Depois da entrega o cartão só mostra os pagamentos, sem deixar mexer.
class PagamentosCard extends StatelessWidget {
  final String status;
  final SaldoOrdem saldo;
  final List<Pagamento> pagamentos;
  final void Function(int valorCentavos, FormaPagamento forma) aoRegistrar;
  final void Function(Pagamento pagamento) aoExcluir;

  const PagamentosCard({
    super.key,
    required this.status,
    required this.saldo,
    required this.pagamentos,
    required this.aoRegistrar,
    required this.aoExcluir,
  });

  Future<void> _registrar(BuildContext context) async {
    final novo = await showDialog<_NovoPagamento>(
      context: context,
      builder: (context) => _PagamentoDialog(status: status, saldo: saldo),
    );
    if (novo != null) aoRegistrar(novo.valorCentavos, novo.forma);
  }

  Future<void> _excluir(BuildContext context, Pagamento pagamento) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Pagamento'),
        content: Text(
          'Apagar o pagamento de ${formatarReais(pagamento.valorCentavos)} '
          '(${pagamento.forma.rotulo})? Use quando foi lançado errado ou o '
          'dinheiro foi devolvido ao cliente.',
        ),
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
    if (confirmar == true) aoExcluir(pagamento);
  }

  @override
  Widget build(BuildContext context) {
    final entregue = StatusOrdem.normalizar(status) == StatusOrdem.concluido;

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
                Icon(Icons.payments_outlined, color: Color(0xFF1565C0)),
                SizedBox(width: 8),
                Text(
                  'Pagamentos',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _linha('Total', saldo.totalCentavos),
            _linha('Pago', saldo.pagoCentavos),
            if (saldo.devolverCentavos > 0)
              _linha('Devolver ao cliente', saldo.devolverCentavos, cor: Colors.red)
            else if (saldo.faltaCentavos > 0)
              _linha('Falta', saldo.faltaCentavos, cor: const Color(0xFFD35400))
            else
              _linha('Falta', 0, cor: const Color(0xFF2E7D32)),
            if (pagamentos.isNotEmpty) const Divider(height: 24),
            for (final p in pagamentos)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_dataCurta(p.dataPagamento)} • ${p.forma.rotulo}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF2C3E50)),
                    ),
                  ),
                  Text(
                    formatarReais(p.valorCentavos),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                  if (!entregue)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                      onPressed: () => _excluir(context, p),
                      tooltip: 'Excluir pagamento',
                    ),
                ],
              ),
            if (!entregue && saldo.faltaCentavos > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => _registrar(context),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(
                    'Registrar Pagamento',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1565C0),
                    side: const BorderSide(color: Color(0xFF1565C0)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _linha(String rotulo, int centavos, {Color? cor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rotulo,
              style: TextStyle(fontSize: 13, color: cor ?? Colors.grey, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            formatarReais(centavos),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: cor ?? const Color(0xFF2C3E50)),
          ),
        ],
      ),
    );
  }

  static String _dataCurta(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

typedef _NovoPagamento = ({int valorCentavos, FormaPagamento forma});

class _PagamentoDialog extends StatefulWidget {
  final String status;
  final SaldoOrdem saldo;

  const _PagamentoDialog({required this.status, required this.saldo});

  @override
  State<_PagamentoDialog> createState() => _PagamentoDialogState();
}

class _PagamentoDialogState extends State<_PagamentoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _formaKey = GlobalKey<FormFieldState<FormaPagamento>>();

  // O mais comum é pagar tudo o que falta, então o campo já vem preenchido.
  late final _valorController =
      TextEditingController(text: formatarValor(widget.saldo.faltaCentavos));

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }

  void _registrar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<_NovoPagamento>(context, (
      valorCentavos: lerCentavos(_valorController.text)!,
      forma: _formaKey.currentState!.value!,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar Pagamento'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor Recebido (R\$)',
                  prefixIcon: Icon(Icons.payments),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                // Tocar seleciona tudo, para digitar o sinal sem apagar antes.
                onTap: () => _valorController.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: _valorController.text.length,
                ),
                validator: (v) {
                  final centavos = lerCentavos(v ?? '');
                  if (centavos == null) return valorInvalido;
                  return impedimentoParaPagar(
                    status: widget.status,
                    valorCentavos: centavos,
                    saldo: widget.saldo,
                  );
                },
              ),
              const SizedBox(height: 16),
              FormField<FormaPagamento>(
                key: _formaKey,
                validator: (forma) => forma == null ? 'Escolha a forma de pagamento' : null,
                builder: (campo) => InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Forma de Pagamento',
                    errorText: campo.errorText,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final forma in FormaPagamento.values)
                        ChoiceChip(
                          label: Text(forma.rotulo),
                          selected: campo.value == forma,
                          onSelected: (_) => campo.didChange(forma),
                        ),
                    ],
                  ),
                ),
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
          onPressed: _registrar,
          child: const Text('Registrar'),
        ),
      ],
    );
  }
}
