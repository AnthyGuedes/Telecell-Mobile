import 'dart:io';

import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/regras/atendimento.dart';
import 'package:aoo_clientes/servidor/arquivo.dart';
import 'package:aoo_clientes/servidor/cofre.dart';
import 'package:aoo_clientes/servidor/portaria.dart';
import 'package:aoo_clientes/servidor/servidor.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_static/shelf_static.dart';

const _porta = 8080;

/// O programa que fica ligado no PC da loja.
///
///     servidor              liga o servidor
///     servidor nova-senha   troca a senha do dono, se ele esqueceu
Future<void> main(List<String> argumentos) async {
  final pastas = _Pastas.achar();
  try {
    switch (argumentos) {
      case []:
        await _ligar(pastas);
      case ['nova-senha']:
        await _novaSenha(pastas);
      default:
        stderr.writeln('Use: servidor, ou servidor nova-senha');
        exitCode = 64;
    }
  } on RegraException catch (e) {
    stderr.writeln(e.motivo);
    exitCode = 1;
  }
}

class _Pastas {
  final String site;
  final String dados;

  const _Pastas(this.site, this.dados);

  File get banco => File(p.join(dados, 'telecell.db'));

  /// Montado, o programa usa as pastas ao lado dele. Com `dart run`, usa a
  /// `build` do projeto, que o Git ignora: o banco nunca vai para o GitHub.
  factory _Pastas.achar() {
    final programa = File(Platform.resolvedExecutable);
    final montado = p.basenameWithoutExtension(programa.path) != 'dart';
    final base = montado ? programa.parent.path : p.join(Directory.current.path, 'build');
    return _Pastas(
      p.join(base, montado ? 'site' : 'web'),
      p.join(base, 'dados'),
    );
  }
}

AppDatabase _abrirBanco(_Pastas pastas) {
  Directory(pastas.dados).createSync(recursive: true);
  return AppDatabase.comConexao(abrirArquivo(pastas.banco));
}

/// Dois servidores no mesmo banco fariam travas separadas, então a porta é
/// reservada antes de abrir o arquivo.
Future<HttpServer> _reservarPorta() async {
  try {
    return await HttpServer.bind(InternetAddress.anyIPv4, _porta);
  } on SocketException {
    throw const RegraException(
      'A porta $_porta já está em uso. O servidor deve estar aberto em outra '
      'janela: feche a outra antes.',
    );
  }
}

Future<void> _ligar(_Pastas pastas) async {
  if (!File(p.join(pastas.site, 'index.html')).existsSync()) {
    throw RegraException('Não achei as telas em ${pastas.site}.');
  }
  final porta = await _reservarPorta();
  final banco = _abrirBanco(pastas);
  final servidor = Servidor(
    banco,
    site: createStaticHandler(pastas.site, defaultDocument: 'index.html'),
  );
  shelf_io.serveRequests(porta, servidor.atender);

  stdout.writeln('Telecell ligado. Deixe esta janela aberta.\n');
  stdout.writeln('Neste PC:            http://localhost:$_porta');
  for (final rede in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
    for (final endereco in rede.addresses) {
      stdout.writeln('Nos outros aparelhos: http://${endereco.address}:$_porta  (${rede.name})');
    }
  }

  await ProcessSignal.sigint.watch().first;
  await porta.close();
  await banco.close();
  exit(0);
}

Future<void> _novaSenha(_Pastas pastas) async {
  final porta = await _reservarPorta();
  final banco = _abrirBanco(pastas);
  try {
    final senha = _lerSenha('Nova senha do dono: ');
    if (_lerSenha('Repita a senha: ') != senha) {
      throw const RegraException('As senhas não são iguais. Nada mudou.');
    }
    await Portaria(banco, const Cofre(), DateTime.now).novaSenhaDoDono(senha);
    stdout.writeln('Senha trocada. Ligue o servidor e entre com ela.');
  } finally {
    await banco.close();
    await porta.close();
  }
}

String _lerSenha(String pergunta) {
  stdout.write(pergunta);
  final escondida = stdin.hasTerminal;
  if (escondida) stdin.echoMode = false;
  final senha = stdin.readLineSync() ?? '';
  if (escondida) stdin.echoMode = true;
  stdout.writeln();
  return senha;
}
