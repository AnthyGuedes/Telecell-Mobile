import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../database/app_database.dart';
import '../regras/atendimento.dart';

/// Em que ponto da entrada este aparelho está.
enum Entrada { procurando, semServidor, primeiroAcesso, fora, dentro }

/// Quem está usando este aparelho.
class PerfilAtual {
  final int id;
  final String nome;
  final bool dono;

  PerfilAtual.deJson(Map<String, dynamic> j) : id = j['id'], nome = j['nome'], dono = j['dono'];
}

/// Um perfil na tela do dono, com o aparelho em que está aberto.
class PerfilDaEquipe extends PerfilAtual {
  final bool ativo;
  final String? aparelho;
  final DateTime? desde;

  PerfilDaEquipe.deJson(super.j)
      : ativo = j['ativo'],
        aparelho = j['aparelho'],
        desde = _data(j['desde']),
        super.deJson();
}

/// Uma linha de quem fez o quê.
class RegistroLido {
  final String quem;
  final String acao;
  final DateTime quando;

  RegistroLido.deJson(Map<String, dynamic> j)
      : quem = j['quem'] ?? '?',
        acao = j['acao'],
        quando = _data(j['quando'])!;
}

/// Como estão as cópias de segurança. Os [avisos] já vêm prontos para mostrar.
class SituacaoDasCopias {
  final bool configurada;
  final String? nuvem;
  final String? hd;
  final DateTime? ultimaNuvem;
  final DateTime? ultimaHd;
  final List<String> avisos;

  SituacaoDasCopias.deJson(Map<String, dynamic> j)
      : configurada = j['configurada'],
        nuvem = j['nuvem'],
        hd = j['hd'],
        ultimaNuvem = _data(j['ultima-nuvem']),
        ultimaHd = _data(j['ultima-hd']),
        avisos = (j['avisos'] as List).cast();
}

/// Tudo o que a tela da OS mostra.
class DetalhesDaOrdem {
  final OrdemComCliente ordem;
  final List<OrdemComCliente> outrosConsertos;
  final List<Pagamento> pagamentos;
  final Aprovacao? aprovacao;
  final Aprovacao? recusa;
  final List<RegistroLido> registros;

  DetalhesDaOrdem.deJson(Map<String, dynamic> j)
      : ordem = _ordem(j['ordem']),
        outrosConsertos = _lista(j['outrosConsertos'], _ordem),
        pagamentos = _lista(j['pagamentos'], Pagamento.fromJson),
        aprovacao = _talvez(j['aprovacao'], Aprovacao.fromJson),
        recusa = _talvez(j['recusa'], Aprovacao.fromJson),
        registros = _lista(j['registros'], RegistroLido.deJson);
}

/// A OS que este aparelho travou. As mudanças só valem com ela.
typedef OrdemTravada = ({int ordemId, int trava});

/// O servidor não respondeu. A gravação pode ter entrado ou não.
class SemServidor extends RegraException {
  const SemServidor()
      : super('O servidor não respondeu. Veja se este aparelho está no Wi-Fi da '
            'loja e confira se foi gravado antes de tentar de novo.');
}

/// O perfil está aberto em outro aparelho.
class PerfilEmOutroAparelho extends RegraException {
  /// Só o dono, no PC do servidor.
  final bool podeEncerrar;

  const PerfilEmOutroAparelho(super.motivo, {required this.podeEncerrar});
}

/// O servidor da loja, visto pelas telas. Quem confere as regras e grava é
/// ele: aqui só vão os pedidos.
class Loja extends ChangeNotifier {
  static late Loja atual;

  factory Loja() => atual;

  Loja.com(this._cliente);

  static const _espera = Duration(seconds: 15);

  final http.Client _cliente;

  Entrada entrada = Entrada.procurando;
  PerfilAtual? perfil;

  /// Este navegador está no próprio PC do servidor.
  bool noPc = false;

  /// Por que a tela de entrada apareceu de repente.
  String? avisoDeSaida;

  Future<dynamic> _pedir(String operacao, [Map<String, Object?> dados = const {}]) async {
    final http.Response resposta;
    try {
      resposta = await _cliente
          .post(
            Uri.base.resolve('/api/$operacao'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode(dados),
          )
          .timeout(_espera);
    } on http.ClientException {
      throw const SemServidor();
    } on TimeoutException {
      throw const SemServidor();
    }

    final Object? corpo;
    try {
      corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      throw const SemServidor();
    }
    if (resposta.statusCode == 200) return corpo;

    final erro = corpo as Map<String, dynamic>;
    final motivo = erro['motivo'] as String;
    if (resposta.statusCode == 401 && entrada == Entrada.dentro) {
      avisoDeSaida = 'O acesso deste aparelho foi encerrado. Entre de novo.';
      _mudarPara(Entrada.fora);
    }
    throw switch (erro['codigo']) {
      'perfilAberto' => PerfilEmOutroAparelho(motivo, podeEncerrar: erro['podeEncerrar']),
      'cadastroMudou' => CadastroMudou(Cliente.fromJson(erro['atual'])),
      _ => RegraException(motivo),
    };
  }

  void _mudarPara(Entrada nova, {PerfilAtual? perfil}) {
    entrada = nova;
    this.perfil = perfil;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ENTRADA
  // ---------------------------------------------------------------------------

  /// Descobre se este aparelho já entrou.
  Future<void> conhecer() async {
    _mudarPara(Entrada.procurando);
    try {
      final situacao = await _pedir('situacao');
      noPc = situacao['noPc'];
      final perfil = _talvez(situacao['perfil'], PerfilAtual.deJson);
      _mudarPara(
        perfil != null
            ? Entrada.dentro
            : situacao['temDono']
                ? Entrada.fora
                : Entrada.primeiroAcesso,
        perfil: perfil,
      );
    } on RegraException {
      _mudarPara(Entrada.semServidor);
    }
  }

  Future<void> entrar(String nome, String senha, {bool encerrarOutro = false}) => _entrarPor(
      'entrar', {'nome': nome, 'senha': senha, 'encerrarOutro': encerrarOutro});

  Future<void> criarDono(String nome, String senha) =>
      _entrarPor('criarDono', {'nome': nome, 'senha': senha});

  Future<void> _entrarPor(String operacao, Map<String, Object?> dados) async {
    final perfil = PerfilAtual.deJson(await _pedir(operacao, dados));
    avisoDeSaida = null;
    _mudarPara(Entrada.dentro, perfil: perfil);
  }

  Future<void> sair() async {
    await _pedir('sair');
    _mudarPara(Entrada.fora);
  }

  Future<void> trocarSenha(String atual, String nova) =>
      _pedir('trocarSenha', {'atual': atual, 'nova': nova});

  // ---------------------------------------------------------------------------
  // CLIENTES E CONSULTAS
  // ---------------------------------------------------------------------------

  Future<List<Cliente>> listarClientes() async =>
      _lista(await _pedir('listarClientes'), Cliente.fromJson);

  Future<Cliente?> buscarClientePorCpf(String cpf) async =>
      _talvez(await _pedir('buscarClientePorCpf', {'cpf': cpf}), Cliente.fromJson);

  Future<void> inserirCliente({
    required String nome,
    required String telefone,
    required String cpf,
  }) =>
      _pedir('inserirCliente', {'nome': nome, 'telefone': telefone, 'cpf': cpf});

  /// [antes] é o cadastro que estava na tela: se ele mudou em outro aparelho,
  /// o servidor recusa com [CadastroMudou].
  Future<void> atualizarCliente(Cliente cliente, {required Cliente antes}) => _pedir(
      'atualizarCliente', {'cliente': cliente.toJson(), 'antes': antes.toJson()});

  Future<void> excluirCliente(int id) => _pedir('excluirCliente', {'id': id});

  Future<List<String>> listarModelos() async =>
      (await _pedir('listarModelos') as List).cast<String>();

  Future<List<ModeloVolume>> obterVolumePorModelo() async => _lista(
        await _pedir('volumePorModelo'),
        (j) => ModeloVolume(modelo: j['modelo'], volume: j['volume']),
      );

  Future<List<OrdemComCliente>> listarOrdensComCliente({int? clienteId}) async =>
      _lista(await _pedir('listarOrdens', {'clienteId': clienteId}), _ordem);

  // ---------------------------------------------------------------------------
  // ORDEM DE SERVIÇO
  // ---------------------------------------------------------------------------

  /// Com [aparelhoId], a ficha já existe, e [senha] vazia usa a da última vez.
  Future<void> inserirOrdem({
    required String tipo,
    required int clienteId,
    int? aparelhoId,
    String? modelo,
    String? cor,
    String? armazenamento,
    String? imei,
    String? senha,
    required bool checkDisplay,
    required bool checkTouch,
    required bool deixouChip,
    required bool deixouPelicula,
    required bool deixouCapinha,
    required String problema,
    String? servico,
    int? valorCentavos,
  }) =>
      _pedir('inserirOrdem', {
        'tipo': tipo,
        'clienteId': clienteId,
        'aparelhoId': aparelhoId,
        'modelo': modelo,
        'cor': cor,
        'armazenamento': armazenamento,
        'imei': imei,
        'senha': senha,
        'checkDisplay': checkDisplay,
        'checkTouch': checkTouch,
        'deixouChip': deixouChip,
        'deixouPelicula': deixouPelicula,
        'deixouCapinha': deixouCapinha,
        'problema': problema,
        'servico': servico,
        'valor': valorCentavos,
      });

  /// `null` se a OS foi apagada.
  Future<DetalhesDaOrdem?> detalhesDaOrdem(int id) async =>
      _talvez(await _pedir('detalhesDaOrdem', {'ordemId': id}), DetalhesDaOrdem.deJson);

  /// O servidor anota quem viu.
  Future<String> verSenha(int id) async => await _pedir('verSenha', {'ordemId': id});

  /// Trava a OS para este aparelho. Se outra pessoa está com ela, volta o nome
  /// em [ocupadaPor]. O dono pode [tomar] a trava.
  Future<({OrdemTravada? travada, String? ocupadaPor})> travar(int id, {bool tomar = false}) async {
    final j = await _pedir(tomar ? 'tomarTrava' : 'travar', {'ordemId': id});
    final trava = j['trava'] as int?;
    return (
      travada: trava == null ? null : (ordemId: id, trava: trava),
      ocupadaPor: j['ocupadaPor'] as String?,
    );
  }

  Future<bool> renovarTrava(OrdemTravada os) async => await _mudar('renovarTrava', os);

  Future<void> soltarTrava(OrdemTravada os) => _mudar('soltarTrava', os);

  Future<dynamic> _mudar(String operacao, OrdemTravada os,
          [Map<String, Object?> dados = const {}]) =>
      _pedir(operacao, {'ordemId': os.ordemId, 'trava': os.trava, ...dados});

  Future<void> salvarProposta(OrdemTravada os, {required String servico, required int valorCentavos}) =>
      _mudar('salvarProposta', os, {'servico': servico, 'valor': valorCentavos});

  Future<void> aprovarOrcamento(OrdemTravada os, {required String servico, required int valorCentavos}) =>
      _mudar('aprovarOrcamento', os, {'servico': servico, 'valor': valorCentavos});

  Future<void> recusarOrcamento(OrdemTravada os, {required String diagnostico, int? valorCentavos}) =>
      _mudar('recusarOrcamento', os, {'servico': diagnostico, 'valor': valorCentavos});

  Future<void> aprovarNovoValor(OrdemTravada os, {required String servico, required int valorCentavos}) =>
      _mudar('aprovarNovoValor', os, {'servico': servico, 'valor': valorCentavos});

  Future<void> concluirReparo(OrdemTravada os, {required String servico, required int valorCentavos}) =>
      _mudar('concluirReparo', os, {'servico': servico, 'valor': valorCentavos});

  Future<void> mudarStatus(OrdemTravada os, String novo) =>
      _mudar('mudarStatus', os, {'status': novo});

  Future<void> registrarPagamento(OrdemTravada os,
          {required int valorCentavos, required FormaPagamento forma}) =>
      _mudar('registrarPagamento', os, {'valor': valorCentavos, 'forma': forma.name});

  Future<void> excluirPagamento(OrdemTravada os, Pagamento pagamento) =>
      _mudar('excluirPagamento', os, {'pagamentoId': pagamento.id});

  Future<void> entregarAparelho(OrdemTravada os) => _mudar('entregarAparelho', os);

  Future<void> excluirOrdem(OrdemTravada os) => _mudar('excluirOrdem', os);

  // ---------------------------------------------------------------------------
  // SÓ DO DONO
  // ---------------------------------------------------------------------------

  Future<List<PerfilDaEquipe>> listarPerfis() async =>
      _lista(await _pedir('listarPerfis'), PerfilDaEquipe.deJson);

  Future<void> criarPerfil(String nome, String senha) =>
      _pedir('criarPerfil', {'nome': nome, 'senha': senha});

  Future<void> novaSenha(int perfilId, String senha) =>
      _pedir('novaSenha', {'perfilId': perfilId, 'senha': senha});

  Future<void> ativarPerfil(int perfilId, bool ativo) =>
      _pedir('ativarPerfil', {'perfilId': perfilId, 'ativo': ativo});

  Future<void> encerrarAcesso(int perfilId) => _pedir('encerrarAcesso', {'perfilId': perfilId});

  /// O que não aparece dentro de nenhuma OS: o que foi apagado, os cadastros e
  /// os perfis.
  Future<List<RegistroLido>> registroGeral() async =>
      _lista(await _pedir('registroGeral'), RegistroLido.deJson);

  Future<SituacaoDasCopias> situacaoDasCopias() async =>
      SituacaoDasCopias.deJson(await _pedir('situacaoDasCopias'));

  Future<void> copiarAgora() => _pedir('copiarAgora');

  /// Sem [senha], continua a que já existe.
  Future<void> configurarCopias({required String nuvem, required String hd, String? senha}) =>
      _pedir('configurarCopias', {'nuvem': nuvem, 'hd': hd, 'senha': senha});
}

List<T> _lista<T>(dynamic itens, T Function(Map<String, dynamic>) ler) =>
    [for (final item in itens as List) ler(item)];

T? _talvez<T>(dynamic item, T Function(Map<String, dynamic>) ler) => item == null ? null : ler(item);

DateTime? _data(dynamic ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);

OrdemComCliente _ordem(Map<String, dynamic> j) => OrdemComCliente(
      ordem: OrdemDeServico.fromJson(j['ordem']),
      aparelho: Aparelho.fromJson(j['aparelho']),
      cliente: Cliente.fromJson(j['cliente']),
    );
