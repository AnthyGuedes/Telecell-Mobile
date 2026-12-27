import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/regras/dinheiro.dart';

void main() {
  group('lerCentavos', () {
    const aceitos = {
      '1.250': 125000, // antes virava R$ 1,25
      '1.250,50': 125050,
      '1250,5': 125050,
      '1250': 125000,
      '12.50': 1250, // teclado que só tem ponto
      '12.5': 1250,
      '1.250.000': 125000000,
      'R\$ 1.250,00': 125000,
      ' 90 ': 9000,
      '0,50': 50,
      '0': 0,
    };
    aceitos.forEach((texto, centavos) {
      test('"$texto" vale $centavos centavos', () {
        expect(lerCentavos(texto), centavos);
      });
    });

    for (final texto in ['', 'abc', '-5', '1,2,3', '1.25.0', '1250.000', '0.500', '12,345', '9999999999']) {
      test('"$texto" não é um valor', () {
        expect(lerCentavos(texto), isNull);
      });
    }
  });

  test('formatarReais usa ponto no milhar e vírgula nos centavos', () {
    expect(formatarReais(5), 'R\$ 0,05');
    expect(formatarReais(90000), 'R\$ 900,00');
    expect(formatarReais(125050), 'R\$ 1.250,50');
    expect(formatarReais(125000000), 'R\$ 1.250.000,00');
    expect(formatarReais(-1000), 'R\$ -10,00');
    expect(formatarValor(125050), '1.250,50');
  });

  test('o que formatarReais escreve, lerCentavos entende', () {
    for (final centavos in [0, 1, 99, 100, 12345, 99999999]) {
      expect(lerCentavos(formatarReais(centavos)), centavos);
    }
  });

  test('centavosDeReais arredonda a sobra do double', () {
    expect(centavosDeReais(1.1 + 2.2), 330);
    expect(centavosDeReais(1250.5), 125050);
  });
}
