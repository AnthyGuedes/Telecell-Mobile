/// Regras da loja sobre orçamento, pagamento e entrega.
///
/// Nada aqui conhece tela ou banco, para que cada regra tenha teste próprio e
/// possa ser usada também pelo servidor local. As funções `impedimento...`
/// devolvem o motivo do bloqueio, ou `null` quando pode seguir.
library;

import 'dinheiro.dart';

abstract final class TipoRegistro {
  static const os = 'OS';
  static const orcamento = 'Orçamento';
}

abstract final class StatusOrdem {
  static const pendente = 'Pendente';
  static const emManutencao = 'Em Manutenção';
  static const aguardandoRetirada = 'Aguardando Retirada';
  static const concluido = 'Concluído';

  /// Registros antigos usam "Aberta" e "Concluída" para os mesmos estados.
  static String normalizar(String status) => switch (status) {
        'Aberta' => pendente,
        'Concluída' => concluido,
        _ => status,
      };
}

enum FormaPagamento {
  pix('Pix'),
  dinheiro('Dinheiro'),
  debito('Débito'),
  credito('Crédito');

  const FormaPagamento(this.rotulo);

  final String rotulo;
}

/// De onde veio a resposta do cliente a um valor.
enum OrigemResposta {
  /// OS aberta direto, com o valor combinado no balcão.
  balcao,

  /// Orçamento aprovado ou recusado.
  orcamento,

  /// Aumento aprovado durante o conserto.
  novoValor,
}

/// Uma regra da loja impediu a operação. [motivo] pode ir direto para a tela.
class RegraException implements Exception {
  final String motivo;

  const RegraException(this.motivo);

  @override
  String toString() => motivo;
}

class SaldoOrdem {
  final int totalCentavos;
  final int pagoCentavos;

  const SaldoOrdem({required this.totalCentavos, required this.pagoCentavos});

  int get faltaCentavos =>
      pagoCentavos < totalCentavos ? totalCentavos - pagoCentavos : 0;

  /// Acontece quando o valor cai depois que o cliente já pagou.
  int get devolverCentavos =>
      pagoCentavos > totalCentavos ? pagoCentavos - totalCentavos : 0;
}

/// O orçamento aprovado só muda por acordo (CDC, art. 40, § 2º). Cobrar menos
/// passa direto.
bool precisaNovaAprovacao({
  required int valorCentavos,
  required int aprovadoCentavos,
}) =>
    valorCentavos > aprovadoCentavos;

/// Aprovar ou recusar só vale para orçamento que ainda espera resposta.
String? impedimentoParaResponder({required String status}) =>
    StatusOrdem.normalizar(status) == StatusOrdem.pendente
        ? null
        : 'Este orçamento já foi respondido.';

/// Valor e serviço só mudam com o aparelho na bancada.
String? impedimentoParaMudarValor({required String status}) =>
    status == StatusOrdem.emManutencao
        ? null
        : 'O valor só pode mudar com o aparelho em manutenção.';

String? impedimentoParaMudarStatus({
  required String tipo,
  required String atual,
  required String novo,
}) {
  final de = StatusOrdem.normalizar(atual);
  if (de == StatusOrdem.concluido) return 'Este aparelho já foi entregue.';
  if (de == StatusOrdem.pendente) {
    return 'Aprove ou recuse o orçamento para mudar o status.';
  }
  if (novo == StatusOrdem.concluido) {
    return 'Use "Confirmar Entrega" para concluir.';
  }
  if (tipo == TipoRegistro.os && novo == StatusOrdem.pendente) {
    return 'O cliente já aprovou este serviço.';
  }
  if (tipo != TipoRegistro.os && novo == StatusOrdem.emManutencao) {
    return 'O cliente ainda não aprovou este orçamento.';
  }
  return null;
}

String? impedimentoParaPagar({
  required String status,
  required int valorCentavos,
  required SaldoOrdem saldo,
}) {
  final atual = StatusOrdem.normalizar(status);
  if (atual == StatusOrdem.concluido) return 'Este aparelho já foi entregue.';
  if (atual == StatusOrdem.pendente) {
    return 'O cliente ainda não aprovou este orçamento.';
  }
  if (valorCentavos <= 0) return 'Informe um valor maior que zero.';
  if (saldo.faltaCentavos == 0) return 'Não falta nada a pagar.';
  if (valorCentavos > saldo.faltaCentavos) {
    return 'Faltam só ${formatarReais(saldo.faltaCentavos)}.';
  }
  return null;
}

/// O aparelho só sai da loja quitado.
String? impedimentoParaEntregar({
  required String status,
  required SaldoOrdem saldo,
}) {
  final atual = StatusOrdem.normalizar(status);
  if (atual == StatusOrdem.concluido) return 'Este aparelho já foi entregue.';
  if (atual != StatusOrdem.aguardandoRetirada) {
    return 'O aparelho ainda não está pronto para retirada.';
  }
  if (saldo.faltaCentavos > 0) {
    return 'Faltam ${formatarReais(saldo.faltaCentavos)}. '
        'O aparelho só sai da loja quitado.';
  }
  if (saldo.devolverCentavos > 0) {
    return 'O cliente pagou ${formatarReais(saldo.devolverCentavos)} a mais. '
        'Devolva a diferença e corrija os pagamentos.';
  }
  return null;
}
