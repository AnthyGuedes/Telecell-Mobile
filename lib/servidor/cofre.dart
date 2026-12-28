import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';
import 'package:cryptography/helpers.dart';

final _sorteio = Random.secure();

/// Bytes que ninguém consegue adivinhar.
Uint8List sortearBytes(int quantos) =>
    Uint8List.fromList([for (var i = 0; i < quantos; i++) _sorteio.nextInt(256)]);

/// O bilhete que o navegador guarda para provar quem entrou.
String sortearBilhete() => base64Url.encode(sortearBytes(32));

/// O banco guarda só o resumo do bilhete: quem ler o banco não entra com ele.
String resumirBilhete(String bilhete) =>
    base64Url.encode(const DartSha256().hashSync(utf8.encode(bilhete)).bytes);

/// Transforma senhas em resumos, com o Argon2id nos valores que a OWASP
/// recomenda (19 MiB, 2 passadas). Só os testes usam valores menores.
class Cofre {
  final int memoria;
  final int passadas;

  const Cofre({this.memoria = 19456, this.passadas = 2});

  Future<List<int>> derivar(String senha, List<int> sal, {int? memoria, int? passadas}) async {
    final chave = await DartArgon2id(
      memory: memoria ?? this.memoria,
      iterations: passadas ?? this.passadas,
      parallelism: 1,
      hashLength: 32,
    ).deriveKeyFromPassword(password: senha, nonce: sal);
    return chave.extractBytes();
  }

  /// Os valores usados vão junto, para poderem subir sem invalidar as senhas.
  Future<String> resumir(String senha) async {
    final sal = sortearBytes(16);
    final resumo = await derivar(senha, sal);
    return 'argon2id:$memoria:$passadas:${base64Url.encode(sal)}:${base64Url.encode(resumo)}';
  }

  Future<bool> confere(String senha, String resumo) async {
    final partes = resumo.split(':');
    final calculado = await derivar(
      senha,
      base64Url.decode(partes[3]),
      memoria: int.parse(partes[1]),
      passadas: int.parse(partes[2]),
    );
    return constantTimeBytesEquality.equals(calculado, base64Url.decode(partes[4]));
  }
}
