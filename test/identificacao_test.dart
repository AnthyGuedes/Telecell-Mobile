import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/regras/identificacao.dart';

void main() {
  test('arrumarTexto tira só os espaços que sobram', () {
    expect(arrumarTexto('  iPhone   13 '), 'iPhone 13');
    expect(arrumarTexto('Moto G7'), 'Moto G7');
  });

  group('CPF', () {
    test('com ou sem pontuação é o mesmo', () {
      for (final texto in ['000.000.001-91', '00000000191', ' 000 000 001 91 ']) {
        expect(normalizarCpf(texto), '00000000191');
      }
    });

    test('um pedaço também perde a pontuação, para a busca', () {
      expect(normalizarCpf('000.000.0'), '0000000');
    });

    test('o que não é número volta como foi digitado', () {
      expect(normalizarCpf(' Não  tem '), 'Não tem');
      expect(normalizarCpf('000.000.001-91 (mãe)'), '000.000.001-91 (mãe)');
      expect(normalizarCpf('-'), '-');
    });

    test('aparece com pontuação só quando tem 11 números', () {
      expect(formatarCpf('00000000191'), '000.000.001-91');
      expect(formatarCpf('123'), '123');
      expect(formatarCpf('123456789012'), '123456789012');
      expect(formatarCpf('Não tem'), 'Não tem');
    });
  });

  group('modelo', () {
    test('maiúscula e espaço não criam outro modelo', () {
      for (final texto in ['iPhone 13', 'iphone 13', 'IPHONE13', ' iPhone  13 ']) {
        expect(chaveModelo(texto), 'iphone13');
      }
    });

    test('outro número ou outra letra é outro modelo', () {
      expect(chaveModelo('iPhone 13'), isNot(chaveModelo('iPhone 13 Pro')));
      expect(chaveModelo('Moto G7'), isNot(chaveModelo('Moto G71')));
    });
  });

  group('IMEI', () {
    test('aceita 15 números, com ou sem espaços e traços', () {
      expect(lerImei('000000000000000'), '000000000000000');
      expect(lerImei(' 00-000000-000000-0 '), '000000000000000');
    });

    test('recusa número a mais, a menos ou letra', () {
      for (final texto in ['', '00000000000000', '0000000000000000', '00000000000000A']) {
        expect(lerImei(texto), isNull);
      }
    });
  });
}
