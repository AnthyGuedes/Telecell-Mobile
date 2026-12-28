/// Como reconhecer que dois textos falam do mesmo cliente ou do mesmo modelo.
///
/// Nada aqui conhece tela ou banco, para que cada regra tenha teste próprio e
/// possa ser usada também pelo servidor local.
library;

final RegExp _pontuacao = RegExp(r'[\s.\-/]');

/// Tira os espaços das pontas e os repetidos no meio.
String arrumarTexto(String texto) =>
    texto.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Deixa o CPF só com os números, para "000.000.000-00" e "00000000000" serem
/// o mesmo cadastro. O que não é número volta como foi digitado.
String normalizarCpf(String texto) {
  final numeros = texto.replaceAll(_pontuacao, '');
  return RegExp(r'^\d+$').hasMatch(numeros) ? numeros : arrumarTexto(texto);
}

/// Escreve 11 números como "000.000.000-00". Outros textos voltam iguais.
String formatarCpf(String cpf) => cpf.replaceFirstMapped(
      RegExp(r'^(\d{3})(\d{3})(\d{3})(\d{2})$'),
      (m) => '${m[1]}.${m[2]}.${m[3]}-${m[4]}',
    );

/// O que identifica um modelo: "iPhone 13", "iphone 13" e "IPHONE13" são um só.
String chaveModelo(String modelo) =>
    modelo.toLowerCase().replaceAll(RegExp(r'\s'), '');

/// Aviso do campo de IMEI quando [lerImei] não entende o texto.
const imeiInvalido = 'O IMEI tem 15 números';

/// Lê o IMEI digitado, com ou sem espaços e traços, ou devolve `null` se não
/// tiver 15 números.
String? lerImei(String texto) {
  final numeros = texto.replaceAll(_pontuacao, '');
  return RegExp(r'^\d{15}$').hasMatch(numeros) ? numeros : null;
}
