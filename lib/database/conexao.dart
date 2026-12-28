import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Abre o arquivo do banco. Fica fora de `app_database.dart` porque o navegador
/// não abre arquivos, mas usa as mesmas classes de cliente, aparelho e OS.
LazyDatabase abrirConexao() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    // O gestor_os.db era o banco do protótipo: não é lido nem apagado.
    final path = p.join(dir.path, 'telecell.db');
    return NativeDatabase(File(path));
  });
}
