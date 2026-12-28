import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Abre o banco do servidor. O WAL deixa ler enquanto outra pessoa grava.
QueryExecutor abrirArquivo(File arquivo) => NativeDatabase(
      arquivo,
      setup: (banco) => banco.execute('PRAGMA journal_mode = WAL'),
    );
