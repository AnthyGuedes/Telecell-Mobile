import '../core/analyst_engine.dart';

/// ============================================================================
/// MOTOR LOCAL — EM PAUSA
/// ----------------------------------------------------------------------------
/// Os pacotes que rodavam o modelo no aparelho impediam o projeto de instalar:
///   • `flutter_gemma_litertlm ^0.13.1` nunca foi publicado;
///   • `flutter_gemma ^0.13.1` exige um Dart mais novo que o 3.8.1 do projeto.
///
/// A classe continua aqui para que telas e controller não mudem: eles dependem
/// só da interface [AnalystEngine]. Para religar, devolva a inferência a
/// [preparar], [gerarSql] e [gerarRelatorio] e mude [emPausa] para `false`.
/// A implementação anterior está no histórico do Git deste arquivo.
/// ============================================================================
class LocalLlmEngine implements AnalystEngine {
  static const bool emPausa = true;

  static const String avisoPausa =
      'A IA no aparelho está em pausa nesta versão. '
      'O restante do sistema funciona normalmente.';

  /// URL ou caminho do arquivo do modelo (.litertlm ou .task).
  final String origemModelo;

  /// `true` quando [origemModelo] aponta para um arquivo já presente no
  /// aparelho (cartão SD, pasta de downloads) em vez de uma URL.
  final bool origemLocal;

  LocalLlmEngine({
    required this.origemModelo,
    this.origemLocal = false,
  });

  @override
  TipoMotor get tipo => TipoMotor.local;

  @override
  String get nomeModelo => origemModelo.split('/').last;

  @override
  Future<StatusMotor> verificarStatus() async =>
      const StatusMotor.indisponivel(avisoPausa);

  @override
  Future<void> preparar() async =>
      throw const MotorIndisponivelException(avisoPausa);

  @override
  Future<String> gerarSql(String pergunta) async =>
      throw const MotorIndisponivelException(avisoPausa);

  @override
  Future<String> gerarRelatorio({
    required String pergunta,
    required String resultadoJson,
  }) async =>
      throw const MotorIndisponivelException(avisoPausa);

  @override
  Future<void> liberar() async {}
}
