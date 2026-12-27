/// Dinheiro em centavos inteiros.
///
/// Soma de `double` acumula erro (0.1 + 0.2 não dá 0.3), e o aparelho só sai
/// da loja quando o valor pago bate com o total. Por isso toda conta de
/// pagamento usa centavos.
library;

/// Aviso dos campos de valor quando [lerCentavos] não entende o texto.
const valorInvalido = 'Valor inválido. Ex.: 1.250,00';

final RegExp _formatoBrasileiro = RegExp(
  r'^(\d{1,9}|[1-9]\d{0,2}(?:\.\d{3}){1,2})(?:,(\d{1,2}))?$',
);
final RegExp _centavosComPonto = RegExp(r'^(\d{1,9})\.(\d{1,2})$');

/// Lê o valor digitado e devolve em centavos, ou `null` se não for um valor.
///
/// A vírgula separa os centavos e o ponto separa o milhar. Como alguns
/// teclados de celular só oferecem o ponto, "12.5" e "12.50" também são aceitos
/// como centavos. Já "1.250" é mil duzentos e cinquenta.
int? lerCentavos(String texto) {
  final limpo = texto.replaceAll(RegExp(r'R\$|\s'), '');
  final achado =
      _formatoBrasileiro.firstMatch(limpo) ?? _centavosComPonto.firstMatch(limpo);
  if (achado == null) return null;

  final reais = int.parse(achado.group(1)!.replaceAll('.', ''));
  final centavos = int.parse((achado.group(2) ?? '').padRight(2, '0'));
  return reais * 100 + centavos;
}

/// Escreve centavos sem o símbolo, para os campos de texto: "1.250,50".
String formatarValor(int centavos) {
  final absoluto = centavos.abs();
  final reais = (absoluto ~/ 100)
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
  final resto = (absoluto % 100).toString().padLeft(2, '0');
  return '${centavos < 0 ? '-' : ''}$reais,$resto';
}

/// Escreve centavos do jeito que a loja lê: 125050 vira "R$ 1.250,50".
String formatarReais(int centavos) => 'R\$ ${formatarValor(centavos)}';

/// Converte a coluna `valor` das ordens, que ainda guarda reais em `double`.
int centavosDeReais(double reais) => (reais * 100).round();
