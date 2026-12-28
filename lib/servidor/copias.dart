import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' show SecretBox, SecretBoxAuthenticationError, SecretKey, Mac;
import 'package:cryptography/dart.dart';
import 'package:path/path.dart' as p;

import '../database/app_database.dart';
import '../regras/atendimento.dart';
import 'arquivo.dart';
import 'cofre.dart';

/// Onde uma cópia é guardada.
enum Destino {
  /// Pasta que o programa da nuvem envia, uma vez por dia.
  nuvem('a pasta da nuvem'),

  /// HD externo, uma vez por semana, quando está ligado.
  hd('o HD externo');

  const Destino(this.nome);
  final String nome;
}

/// Faz as cópias de segurança criptografadas do banco.
///
/// As pastas e a chave ficam em `copias.json`, ao lado do banco. A senha não é
/// guardada: ela só é necessária para abrir uma cópia em outro PC.
class Copias {
  static const _guardadas = 30;
  static const _horaDaDiaria = 18;
  static const _semana = Duration(days: 7);
  static final _nome = RegExp(r'^telecell-\d{4}-\d\d-\d\d-\d{6}\.tcbk$');

  final AppDatabase _db;
  final Directory _dados;
  final Cofre _cofre;
  final DateTime Function() _agora;

  Map<String, dynamic> _ajustes = {};
  final Map<Destino, String> _falhas = {};
  final Map<Destino, DateTime> _tentarDepois = {};
  Future<void> _fila = Future.value();

  Copias(this._db, this._dados, {Cofre cofre = const Cofre(), DateTime Function() agora = DateTime.now})
      : _cofre = cofre,
        _agora = agora {
    if (_arquivo.existsSync()) _ajustes = jsonDecode(_arquivo.readAsStringSync());
  }

  File get _arquivo => File(p.join(_dados.path, 'copias.json'));

  bool get _configurada => _ajustes['chave'] != null;

  Directory _pasta(Destino destino) => Directory(_ajustes[destino.name] ?? '');

  bool ligado(Destino destino) => _configurada && _pasta(destino).existsSync();

  DateTime? _ultima(Destino destino) {
    final ms = _ajustes['ultima-${destino.name}'] as int?;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  // Troca o arquivo de uma vez, para uma queda de luz não o deixar pela metade.
  void _guardarAjustes() {
    final novo = File('${_arquivo.path}.novo')..writeAsStringSync(jsonEncode(_ajustes), flush: true);
    novo.renameSync(_arquivo.path);
  }

  // ---------------------------------------------------------------------------
  // AJUSTES
  // ---------------------------------------------------------------------------

  /// Sem [senha], continua valendo a que já existe. As cópias antigas só abrem
  /// com a senha da época.
  Future<void> configurar({required String nuvem, required String hd, String? senha}) async {
    if (senha == null && !_configurada) throw const RegraException('Crie a senha da cópia.');
    if (senha != null && senha.length < 12) {
      throw const RegraException('A senha da cópia precisa de pelo menos 12 caracteres.');
    }
    final pastas = {Destino.nuvem: nuvem.trim(), Destino.hd: hd.trim()};
    pastas.forEach((destino, caminho) {
      if (!p.isAbsolute(caminho) || !Directory(caminho).existsSync()) {
        throw RegraException('Não achei ${destino.nome}. Escreva o caminho inteiro, como aparece no '
            'Explorador de Arquivos${destino == Destino.hd ? ', com o HD ligado' : ''}.');
      }
      if (p.equals(caminho, _dados.path) || p.isWithin(_dados.path, caminho)) {
        throw const RegraException('A cópia não pode ficar na pasta do próprio banco.');
      }
    });
    if (p.equals(pastas[Destino.nuvem]!, pastas[Destino.hd]!)) {
      throw const RegraException('A nuvem e o HD precisam ser pastas diferentes.');
    }

    final novos = {..._ajustes};
    if (senha != null) {
      final sal = sortearBytes(16);
      novos['sal'] = base64.encode(sal);
      novos['chave'] = base64.encode(await _cofre.derivar(senha, sal));
    }
    pastas.forEach((destino, caminho) {
      // Pasta ou senha nova: a próxima cópia sai logo.
      if (senha != null || novos[destino.name] != caminho) novos.remove('ultima-${destino.name}');
      novos[destino.name] = caminho;
    });
    _ajustes = novos;
    _guardarAjustes();
    _falhas.clear();
    _tentarDepois.clear();
  }

  Map<String, Object?> situacao() => {
        'configurada': _configurada,
        for (final destino in Destino.values) ...{
          destino.name: _ajustes[destino.name],
          'ultima-${destino.name}': _ultima(destino)?.millisecondsSinceEpoch,
        },
        'avisos': _avisos(),
      };

  List<String> _avisos() {
    if (!_configurada) {
      return ['A cópia de segurança ainda não foi configurada. Se o PC estragar, tudo se perde.'];
    }
    bool atrasada(Destino destino, Duration limite) {
      final ultima = _ultima(destino);
      return ultima == null || _agora().difference(ultima) > limite;
    }

    return [
      for (final MapEntry(key: destino, value: motivo) in _falhas.entries)
        'A última cópia para ${destino.nome} falhou: $motivo',
      if (!_falhas.containsKey(Destino.nuvem) && atrasada(Destino.nuvem, const Duration(days: 2)))
        'Faz mais de 2 dias que não sai cópia para a nuvem.',
      if (!ligado(Destino.hd) && atrasada(Destino.hd, _semana))
        'Está na hora da cópia da semana: ligue o HD externo no PC do servidor.',
    ];
  }

  // ---------------------------------------------------------------------------
  // CÓPIA
  // ---------------------------------------------------------------------------

  /// Faz as cópias que já passaram da hora. O programa chama a cada minuto.
  Future<void> conferirHora() async {
    if (!_configurada) return;
    for (final destino in Destino.values) {
      final espera = _tentarDepois[destino];
      if (!_naHora(destino) || (espera != null && _agora().isBefore(espera))) continue;
      try {
        await copiar(destino);
      } on RegraException {
        // O motivo aparece na tela do dono. Tenta de novo em 10 minutos.
        _tentarDepois[destino] = _agora().add(const Duration(minutes: 10));
      }
    }
  }

  bool _naHora(Destino destino) {
    final ultima = _ultima(destino);
    final agora = _agora();
    switch (destino) {
      case Destino.nuvem:
        // PC desligado às 18h: a cópia sai quando ele ligar.
        final dia = agora.hour >= _horaDaDiaria ? agora.day : agora.day - 1;
        return ultima == null || ultima.isBefore(DateTime(agora.year, agora.month, dia, _horaDaDiaria));
      case Destino.hd:
        return ligado(destino) && (ultima == null || agora.difference(ultima) >= _semana);
    }
  }

  /// Uma cópia por vez.
  Future<void> copiar(Destino destino) {
    final copia = _fila.then((_) => _copiar(destino));
    _fila = copia.catchError((_) {});
    return copia;
  }

  Future<void> _copiar(Destino destino) async {
    if (!_configurada) throw const RegraException('Configure a cópia de segurança antes.');
    final retrato = File(p.join(_dados.path, 'retrato.tmp'));
    final quando = _agora();
    try {
      final pasta = _pasta(destino);
      if (!pasta.existsSync()) throw RegraException('Não achei ${destino.nome}.');
      _apagarSeExistir(retrato);
      // Um retrato inteiro do banco, mesmo com gente usando.
      await _db.customStatement('VACUUM INTO ?', [retrato.path]);

      final sal = base64.decode(_ajustes['sal']);
      final chave = base64.decode(_ajustes['chave']);
      final origem = retrato.path;
      final final_ = p.join(pasta.path, 'telecell-${_carimbo(quando)}.tcbk');
      // Em outra linha de execução, para as telas não esperarem.
      await Isolate.run(() => _gravarCifrado(origem, final_, sal, chave));

      _ajustes['ultima-${destino.name}'] = quando.millisecondsSinceEpoch;
      _guardarAjustes();
      _falhas.remove(destino);
      _apagarAntigas(pasta);
    } catch (e) {
      final motivo = switch (e) {
        RegraException() => e.motivo,
        FileSystemException() => 'não consegui gravar nela (${e.osError?.message ?? e.message}).',
        _ => 'erro inesperado (${e.runtimeType}).',
      };
      _falhas[destino] = motivo;
      throw RegraException('A cópia para ${destino.nome} falhou: $motivo');
    } finally {
      _apagarSeExistir(retrato);
    }
  }

  // Só mexe em arquivo com o nome exato das cópias.
  static void _apagarAntigas(Directory pasta) {
    final copias = [
      for (final arquivo in pasta.listSync().whereType<File>())
        if (_nome.hasMatch(p.basename(arquivo.path))) arquivo,
    ]..sort((a, b) => b.path.compareTo(a.path));
    for (final antiga in copias.skip(_guardadas)) {
      try {
        antiga.deleteSync();
      } on FileSystemException {
        // Em uso pelo programa da nuvem: sai na próxima.
      }
    }
  }
}

void _apagarSeExistir(File arquivo) {
  if (arquivo.existsSync()) arquivo.deleteSync();
}

String _carimbo(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${dois(d.month)}-${dois(d.day)}-${dois(d.hour)}${dois(d.minute)}${dois(d.second)}';
}

// -----------------------------------------------------------------------------
// O ARQUIVO CIFRADO: marca (6) + sal (16) + número único (12) + dados + selo (16)
// -----------------------------------------------------------------------------

final _marca = ascii.encode('TCBK1\n');
const _tamanhoDoSal = 16;
const _tamanhoDoNumero = 12;
const _tamanhoDoSelo = 16;
final _cifra = DartAesGcm.with256bits();

Future<void> _gravarCifrado(String origem, String destino, List<int> sal, List<int> chave) async {
  final claro = File(origem).readAsBytesSync();
  final caixa = await _cifra.encrypt(
    claro,
    secretKey: SecretKey(chave),
    nonce: sortearBytes(_tamanhoDoNumero),
    aad: [..._marca, ...sal],
  );
  final parcial = File('$destino.parcial');
  try {
    parcial.writeAsBytesSync(
      (BytesBuilder(copy: false)
            ..add(_marca)
            ..add(sal)
            ..add(caixa.nonce)
            ..add(caixa.cipherText)
            ..add(caixa.mac.bytes))
          .takeBytes(),
      flush: true,
    );
    // Lê de volta e abre: cópia que não abre não serve. O selo garante que
    // cada byte é o que foi gravado.
    await _decifrar(parcial.readAsBytesSync(), (_) async => chave);
    parcial.renameSync(destino);
  } finally {
    _apagarSeExistir(parcial);
  }
}

bool _comecaComMarca(Uint8List bytes) {
  for (var i = 0; i < _marca.length; i++) {
    if (bytes[i] != _marca[i]) return false;
  }
  return true;
}

Future<List<int>> _decifrar(Uint8List bytes, Future<List<int>> Function(List<int> sal) chaveDe) async {
  final inicio = _marca.length + _tamanhoDoSal + _tamanhoDoNumero;
  if (bytes.length < inicio + _tamanhoDoSelo || !_comecaComMarca(bytes)) {
    throw const RegraException('Este arquivo não é uma cópia do Telecell.');
  }
  final sal = bytes.sublist(_marca.length, _marca.length + _tamanhoDoSal);
  final fim = bytes.length - _tamanhoDoSelo;
  try {
    return await _cifra.decrypt(
      SecretBox(
        Uint8List.sublistView(bytes, inicio, fim),
        nonce: bytes.sublist(inicio - _tamanhoDoNumero, inicio),
        mac: Mac(bytes.sublist(fim)),
      ),
      secretKey: SecretKey(await chaveDe(sal)),
      aad: [..._marca, ...sal],
    );
  } on SecretBoxAuthenticationError {
    throw const RegraException('A senha está errada ou o arquivo está estragado. Nada mudou.');
  }
}

// -----------------------------------------------------------------------------
// RESTAURAÇÃO
// -----------------------------------------------------------------------------

/// Põe a cópia no lugar do banco, com o servidor desligado. O banco de antes
/// não é apagado: ganha outro nome, que é devolvido (`null` se não havia).
Future<String?> restaurarCopia({
  required File copia,
  required String senha,
  required File banco,
  Cofre cofre = const Cofre(),
  DateTime Function() agora = DateTime.now,
}) async {
  if (!copia.existsSync()) throw RegraException('Não achei o arquivo ${copia.path}.');
  final claro = await _decifrar(copia.readAsBytesSync(), (sal) => cofre.derivar(senha, sal));

  banco.parent.createSync(recursive: true);
  final novo = File('${banco.path}.restaurando');
  try {
    novo.writeAsBytesSync(claro, flush: true);
    await _conferirBanco(novo);

    String? guardado;
    final antes = p.join(banco.parent.path, 'telecell-antes-${_carimbo(agora())}.db');
    // O -wal tem as últimas gravações: vai junto com o banco dele.
    for (final fim in ['', '-wal', '-shm']) {
      final arquivo = File('${banco.path}$fim');
      if (!arquivo.existsSync()) continue;
      arquivo.renameSync('$antes$fim');
      if (fim.isEmpty) guardado = antes;
    }
    novo.renameSync(banco.path);
    return guardado;
  } finally {
    for (final fim in ['', '-wal', '-shm']) {
      _apagarSeExistir(File('${novo.path}$fim'));
    }
  }
}

Future<void> _conferirBanco(File arquivo) async {
  final db = AppDatabase.comConexao(abrirArquivo(arquivo));
  try {
    // O SQLite guarda a versão das tabelas no byte 60 do arquivo.
    final versao = ByteData.sublistView(arquivo.readAsBytesSync(), 60, 64).getUint32(0);
    if (versao != db.schemaVersion) {
      throw RegraException('A cópia é da versão $versao do banco, e este programa usa a '
          '${db.schemaVersion}. Use o programa da mesma época.');
    }
    final resposta = await db.customSelect('PRAGMA integrity_check').getSingle();
    if (resposta.data.values.first != 'ok') {
      throw const RegraException('O banco dentro da cópia está estragado. Nada mudou.');
    }
    // Quem estava com o acesso aberto naquele dia entra de novo.
    await db.delete(db.acessos).go();
  } finally {
    await db.close();
  }
}
