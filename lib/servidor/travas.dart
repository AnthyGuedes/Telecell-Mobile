import '../database/app_database.dart';
import '../regras/atendimento.dart';

/// Enquanto uma pessoa mexe em uma OS, ela fica travada para as outras.
///
/// O aparelho avisa a cada poucos segundos que ainda está com a OS aberta. Se
/// ele some por [validade], a trava solta sozinha. Cada trava tem um código:
/// quem perdeu a sua não grava mais com ele, mesmo que a OS esteja livre, até
/// abrir de novo e ver os dados atuais.
///
/// Fica só na memória: se o servidor reiniciar, todas as OS ficam livres.
class Travas {
  static const validade = Duration(minutes: 1);

  final DateTime Function() _agora;
  final Map<int, _Trava> _porOrdem = {};
  int _ultimoCodigo = DateTime.now().microsecondsSinceEpoch;

  Travas(this._agora);

  _Trava? _valida(int ordemId) {
    final trava = _porOrdem[ordemId];
    if (trava == null || trava.vence.isAfter(_agora())) return trava;
    _porOrdem.remove(ordemId);
    return null;
  }

  /// O nome de quem está com a OS, se for outra pessoa.
  String? ocupadaPor(int ordemId, Perfil perfil) {
    final trava = _valida(ordemId);
    return trava == null || trava.perfil.id == perfil.id ? null : trava.perfil.nome;
  }

  /// Trava a OS e devolve o código, ou `null` se outra pessoa está com ela. O
  /// dono pode [tomar] a trava de quem esqueceu a OS aberta.
  int? travar(int ordemId, Perfil perfil, {bool tomar = false}) {
    if (!tomar && ocupadaPor(ordemId, perfil) != null) return null;
    final codigo = ++_ultimoCodigo;
    _porOrdem[ordemId] = _Trava(codigo, perfil, _agora().add(validade));
    return codigo;
  }

  bool _temCodigo(int ordemId, int codigo, Perfil perfil) {
    final trava = _valida(ordemId);
    return trava != null && trava.codigo == codigo && trava.perfil.id == perfil.id;
  }

  /// `false` quando a trava já não vale.
  bool renovar(int ordemId, int codigo, Perfil perfil) {
    if (!_temCodigo(ordemId, codigo, perfil)) return false;
    _porOrdem[ordemId] = _Trava(codigo, perfil, _agora().add(validade));
    return true;
  }

  void exigir(int ordemId, int codigo, Perfil perfil) {
    if (_temCodigo(ordemId, codigo, perfil)) return;
    final outro = ocupadaPor(ordemId, perfil);
    throw RegraException(outro == null
        ? 'Esta OS ficou sem conexão e foi solta. Nada foi gravado: confira os '
            'dados e tente de novo.'
        : '$outro está com esta OS aberta. Nada foi gravado.');
  }

  void soltar(int ordemId, int codigo, Perfil perfil) {
    if (_temCodigo(ordemId, codigo, perfil)) _porOrdem.remove(ordemId);
  }

  /// Quem sai do sistema não deixa OS travada.
  void soltarTodasDe(int perfilId) =>
      _porOrdem.removeWhere((_, trava) => trava.perfil.id == perfilId);
}

class _Trava {
  final int codigo;
  final Perfil perfil;
  final DateTime vence;

  _Trava(this.codigo, this.perfil, this.vence);
}
