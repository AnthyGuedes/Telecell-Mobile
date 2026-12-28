import 'dart:convert';
import 'dart:io';

import 'package:aoo_clientes/servidor/cofre.dart';
import 'package:aoo_clientes/servidor/servidor.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart' as shelf;

/// O cálculo da senha com o mínimo de memória, para os testes não demorarem.
const cofreRapido = Cofre(memoria: 8, passadas: 1);

const senhaDeTeste = 'senha-ficticia';

/// Um navegador de teste: fala com o servidor sem usar a rede e guarda o
/// biscoito, como o navegador de verdade.
class Navegador extends http.BaseClient {
  final Servidor servidor;
  final bool noPc;
  final String agente;
  bool semRede = false;
  String? biscoito;

  Navegador(this.servidor, {this.noPc = false, this.agente = 'Android Mobile Chrome'});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (semRede) throw http.ClientException('sem rede');
    final resposta = await servidor.atender(shelf.Request(
      request.method,
      Uri.parse(noPc ? 'http://localhost:8080' : 'http://192.168.0.10:8080').resolve(request.url.path),
      headers: {
        ...request.headers,
        'user-agent': agente,
        if (biscoito != null) 'cookie': biscoito!,
      },
      body: request.finalize(),
      context: {'shelf.io.connection_info': _Conexao(noPc ? '127.0.0.1' : '192.168.0.20')},
    ));
    final novo = resposta.headers['set-cookie'];
    if (novo != null) biscoito = novo.contains('Max-Age=0') ? null : novo.split(';').first;
    return http.StreamedResponse(resposta.read(), resposta.statusCode, headers: resposta.headers);
  }

  /// Pede uma operação e devolve o status com a resposta.
  Future<(int, dynamic)> pedir(String operacao, [Map<String, Object?> dados = const {}]) async {
    final r = await post(
      Uri.parse('http://loja/api/$operacao'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(dados),
    );
    return (r.statusCode, jsonDecode(utf8.decode(r.bodyBytes)));
  }

  /// Pede uma operação que tem de dar certo.
  Future<dynamic> fazer(String operacao, [Map<String, Object?> dados = const {}]) async {
    final (status, corpo) = await pedir(operacao, dados);
    if (status != 200) throw StateError('$operacao: $status $corpo');
    return corpo;
  }

  Future<void> entrar(String nome) => fazer('entrar', {'nome': nome, 'senha': senhaDeTeste});
}

class _Conexao implements HttpConnectionInfo {
  final String endereco;

  _Conexao(this.endereco);

  @override
  InternetAddress get remoteAddress => InternetAddress(endereco);
  @override
  int get remotePort => 50000;
  @override
  int get localPort => 8080;
}

HttpConnectionInfo conexaoDe(String endereco) => _Conexao(endereco);
