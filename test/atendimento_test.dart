import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/regras/atendimento.dart';

SaldoOrdem saldo(int total, int pago) =>
    SaldoOrdem(totalCentavos: total, pagoCentavos: pago);

void main() {
  group('valor maior que o aprovado', () {
    test('pede nova aprovação', () {
      expect(precisaNovaAprovacao(valorCentavos: 90001, aprovadoCentavos: 90000), isTrue);
    });

    test('valor igual ou menor passa direto', () {
      expect(precisaNovaAprovacao(valorCentavos: 90000, aprovadoCentavos: 90000), isFalse);
      expect(precisaNovaAprovacao(valorCentavos: 80000, aprovadoCentavos: 90000), isFalse);
    });
  });

  test('valor só muda com o aparelho em manutenção', () {
    expect(impedimentoParaMudarValor(status: 'Em Manutenção'), isNull);
    expect(impedimentoParaMudarValor(status: 'Aguardando Retirada'), contains('em manutenção'));
  });

  test('orçamento só é respondido uma vez', () {
    expect(impedimentoParaResponder(status: 'Pendente'), isNull);
    expect(impedimentoParaResponder(status: 'Aberta'), isNull);
    expect(impedimentoParaResponder(status: 'Em Manutenção'), contains('já foi respondido'));
  });

  group('mudar status pelos botões', () {
    String? mudar(String tipo, String de, String para) =>
        impedimentoParaMudarStatus(tipo: tipo, atual: de, novo: para);

    test('não pula a aprovação do orçamento', () {
      expect(mudar('Orçamento', 'Pendente', 'Em Manutenção'), contains('Aprove ou recuse'));
      expect(mudar('Orçamento', 'Aberta', 'Aguardando Retirada'), contains('Aprove ou recuse'));
      expect(mudar('Orçamento', 'Aguardando Retirada', 'Em Manutenção'), contains('não aprovou'));
    });

    test('orçamento recusado pode ser reaberto', () {
      expect(mudar('Orçamento', 'Aguardando Retirada', 'Pendente'), isNull);
    });

    test('OS vai e volta entre a bancada e a retirada', () {
      expect(mudar('OS', 'Em Manutenção', 'Aguardando Retirada'), isNull);
      expect(mudar('OS', 'Aguardando Retirada', 'Em Manutenção'), isNull);
    });

    test('OS aprovada não volta para pendente nem é concluída sem entrega', () {
      expect(mudar('OS', 'Em Manutenção', 'Pendente'), contains('já aprovou'));
      expect(mudar('OS', 'Aguardando Retirada', 'Concluído'), contains('Confirmar Entrega'));
    });

    test('depois da entrega nada muda', () {
      expect(mudar('OS', 'Concluído', 'Em Manutenção'), contains('já foi entregue'));
      expect(mudar('OS', 'Concluída', 'Em Manutenção'), contains('já foi entregue'));
    });
  });

  group('pagamento', () {
    String? pagar(int valor, SaldoOrdem s, {String status = 'Em Manutenção'}) =>
        impedimentoParaPagar(status: status, valorCentavos: valor, saldo: s);

    test('aceita sinal e o restante', () {
      expect(pagar(20000, saldo(90000, 0)), isNull);
      expect(pagar(70000, saldo(90000, 20000)), isNull);
    });

    test('recusa valor zerado, maior que o que falta ou já quitado', () {
      expect(pagar(0, saldo(90000, 0)), contains('maior que zero'));
      expect(pagar(70001, saldo(90000, 20000)), 'Faltam só R\$ 700,00.');
      expect(pagar(100, saldo(90000, 90000)), contains('Não falta nada'));
    });

    test('só recebe depois da aprovação e antes da entrega', () {
      expect(pagar(100, saldo(90000, 0), status: 'Pendente'), contains('não aprovou'));
      expect(pagar(100, saldo(90000, 0), status: 'Concluído'), contains('já foi entregue'));
    });
  });

  group('entrega', () {
    String? entregar(SaldoOrdem s, {String status = 'Aguardando Retirada'}) =>
        impedimentoParaEntregar(status: status, saldo: s);

    test('só libera quitado', () {
      expect(entregar(saldo(90000, 90000)), isNull);
      expect(entregar(saldo(90000, 20000)), startsWith('Faltam R\$ 700,00.'));
    });

    test('orçamento recusado sai sem custo', () {
      expect(entregar(saldo(0, 0)), isNull);
    });

    test('mostra quanto devolver quando o cliente pagou a mais', () {
      expect(entregar(saldo(80000, 90000)), contains('pagou R\$ 100,00 a mais'));
    });

    test('não entrega aparelho que ainda está na bancada', () {
      expect(entregar(saldo(0, 0), status: 'Em Manutenção'), contains('não está pronto'));
    });
  });
}
