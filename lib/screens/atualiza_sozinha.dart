import 'dart:async';

import 'package:flutter/material.dart';

/// Recarrega a tela de tempos em tempos, para mostrar o que mudou nos outros
/// aparelhos. Parada enquanto outra tela ou janela está por cima.
mixin AtualizaSozinha<T extends StatefulWidget> on State<T> {
  Timer? _relogio;

  /// Recarrega sem apagar o que está na tela e sem avisar se falhar.
  Future<void> atualizarEmSilencio();

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(const Duration(seconds: 15), (_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) atualizarEmSilencio();
    });
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }
}
