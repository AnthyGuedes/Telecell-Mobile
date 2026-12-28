import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/ai/core/analyst_engine.dart';
import 'package:aoo_clientes/ai/engines/local_llm_engine.dart';

/// Enquanto a IA no aparelho estiver em pausa, ela precisa avisar com clareza.
/// Sem isso, a tela mostraria um erro técnico ou ficaria carregando para sempre.
void main() {
  final motor = LocalLlmEngine(origemModelo: 'modelo.task');
  final avisaPausa = throwsA(
    isA<MotorIndisponivelException>().having(
      (e) => e.motivo,
      'motivo',
      LocalLlmEngine.avisoPausa,
    ),
  );

  test('status informa que a IA no aparelho não está pronta', () async {
    final status = await motor.verificarStatus();
    expect(status.pronto, isFalse);
    expect(status.descricao, LocalLlmEngine.avisoPausa);
  });

  test('perguntar devolve o aviso de pausa, não um erro técnico', () async {
    await expectLater(motor.preparar(), avisaPausa);
    await expectLater(motor.gerarSql('quanto faturei?'), avisaPausa);
    await expectLater(
      motor.gerarRelatorio(pergunta: 'quanto faturei?', resultadoJson: '[]'),
      avisaPausa,
    );
  });
}
