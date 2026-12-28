import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';

part 'app_database.g.dart';

// =============================================================================
// TABELA: Clientes
// =============================================================================
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get telefone => text()();
  TextColumn get cpf => text()();
}

// =============================================================================
// TABELA: OrdensServico
// =============================================================================
@DataClassName('OrdemDeServico')
class OrdensServico extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Chave estrangeira -> Clientes.id
  IntColumn get clienteId =>
      integer().references(Clientes, #id)();

  TextColumn get tipoRegistro => text()();
  DateTimeColumn get dataEntrada => dateTime()();
  TextColumn get marcaModelo => text()();
  TextColumn get imei => text()();
  TextColumn get senhaDesbloqueio => text()();
  BoolColumn get checkDisplay => boolean().withDefault(const Constant(false))();
  BoolColumn get checkTouch => boolean().withDefault(const Constant(false))();
  TextColumn get problemaRelatado => text()();
  TextColumn get servicoExecutado => text().nullable()();
  RealColumn get valor => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('Aberta'))();
}

// =============================================================================
// TABELA: Aprovacoes — cada resposta do cliente a um valor. Só recebe linhas
// novas: o histórico mostra quanto foi aprovado ou recusado, e quando.
// =============================================================================
@DataClassName('Aprovacao')
class Aprovacoes extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Chave estrangeira -> OrdensServico.id
  IntColumn get ordemId => integer().references(OrdensServico, #id)();

  TextColumn get origem => textEnum<OrigemResposta>()();
  BoolColumn get aprovado => boolean()();
  TextColumn get servico => text()();

  // Vazio quando o cliente desistiu antes de receber um preço
  IntColumn get valorCentavos => integer().nullable()();

  DateTimeColumn get dataResposta => dateTime()();
}

// =============================================================================
// TABELA: Pagamentos — dinheiro recebido. É a fonte do faturamento.
// =============================================================================
class Pagamentos extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Chave estrangeira -> OrdensServico.id
  IntColumn get ordemId => integer().references(OrdensServico, #id)();

  IntColumn get valorCentavos => integer()();
  TextColumn get forma => textEnum<FormaPagamento>()();
  DateTimeColumn get dataPagamento => dateTime()();
}

// =============================================================================
// CLASSE DO BANCO DE DADOS
// =============================================================================
@DriftDatabase(tables: [Clientes, OrdensServico, Aprovacoes, Pagamentos])
class AppDatabase extends _$AppDatabase {
  static AppDatabase _instance = AppDatabase._internal();

  factory AppDatabase() => _instance;

  AppDatabase._internal() : super(_abrirConexao());

  /// Abre o banco em outra conexão, como um banco em memória nos testes.
  AppDatabase.comConexao(super.conexao);

  /// Faz as telas usarem outro banco. Só os testes precisam disto.
  static set atual(AppDatabase banco) => _instance = banco;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrador, versaoAntiga, _) async {
          if (versaoAntiga < 2) {
            await migrador.createTable(aprovacoes);
            await migrador.createTable(pagamentos);
          }
        },
        // O SQLite só confere as chaves estrangeiras quando isto é ligado.
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  // ---------------------------------------------------------------------------
  // CLIENTES — CRUD
  // ---------------------------------------------------------------------------

  /// Insere um novo cliente e retorna o ID gerado.
  Future<int> inserirCliente(ClientesCompanion cliente) =>
      into(clientes).insert(cliente);

  /// Retorna todos os clientes ordenados por nome.
  Future<List<Cliente>> listarClientes() =>
      (select(clientes)..orderBy([(t) => OrderingTerm.asc(t.nome)])).get();

  /// Busca clientes pelo nome (busca parcial, case-insensitive).
  Future<List<Cliente>> buscarClientesPorNome(String nome) =>
      (select(clientes)
            ..where((t) => t.nome.lower().like('%${nome.toLowerCase()}%')))
          .get();

  /// Atualiza os dados de um cliente existente.
  Future<bool> atualizarCliente(Cliente cliente) =>
      update(clientes).replace(cliente);

  /// Exclui um cliente por ID.
  Future<int> excluirCliente(int id) =>
      (delete(clientes)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // ORDENS DE SERVIÇO — CRUD
  // ---------------------------------------------------------------------------

  /// Insere uma nova OS e retorna o ID gerado.
  ///
  /// Na OS aberta direto no balcão, o valor combinado já conta como aprovado.
  Future<int> inserirOrdem(OrdensServicoCompanion ordem) =>
      transaction(() async {
        final id = await into(ordensServico).insert(ordem);
        if (ordem.tipoRegistro.value == TipoRegistro.os) {
          await _guardarResposta(
            id,
            origem: OrigemResposta.balcao,
            aprovado: true,
            servico: ordem.servicoExecutado.value ?? '',
            valorCentavos: centavosDeReais(ordem.valor.value ?? 0),
          );
        }
        return id;
      });

  /// Atualiza uma OS existente.
  Future<bool> atualizarOrdem(OrdensServicoCompanion ordem) =>
      update(ordensServico).replace(ordem);

  /// Exclui uma OS por ID. Com pagamento não pode: o dinheiro já entrou no
  /// faturamento.
  Future<int> excluirOrdem(int id) => transaction(() async {
        if ((await listarPagamentos(id)).isNotEmpty) {
          throw const RegraException(
            'Esta OS tem pagamentos e não pode ser apagada.',
          );
        }
        await (delete(aprovacoes)..where((t) => t.ordemId.equals(id))).go();
        return (delete(ordensServico)..where((t) => t.id.equals(id))).go();
      });

  // ---------------------------------------------------------------------------
  // ORDENS DE SERVIÇO — QUERIES COM JOIN
  // ---------------------------------------------------------------------------

  /// Retorna as OS com os dados do cliente (JOIN Clientes), da mais nova para
  /// a mais antiga. Com [clienteId], só as dele.
  Future<List<OrdemComCliente>> listarOrdensComCliente({int? clienteId}) async {
    final query = select(ordensServico).join([
      innerJoin(clientes, clientes.id.equalsExp(ordensServico.clienteId)),
    ])
      ..orderBy([OrderingTerm.desc(ordensServico.dataEntrada)]);
    if (clienteId != null) query.where(clientes.id.equals(clienteId));

    final rows = await query.get();
    return rows
        .map((row) => OrdemComCliente(
              ordem: row.readTable(ordensServico),
              cliente: row.readTable(clientes),
            ))
        .toList();
  }

  /// Busca OS por nome do cliente ou por status.
  Future<List<OrdemComCliente>> buscarOrdens({
    String? nomeCliente,
    String? status,
  }) async {
    final query = select(ordensServico).join([
      innerJoin(clientes, clientes.id.equalsExp(ordensServico.clienteId)),
    ]);

    if (nomeCliente != null && nomeCliente.isNotEmpty) {
      query.where(
          clientes.nome.lower().like('%${nomeCliente.toLowerCase()}%'));
    }
    if (status != null && status.isNotEmpty) {
      query.where(ordensServico.status.equals(status));
    }

    query.orderBy([OrderingTerm.desc(ordensServico.dataEntrada)]);

    final rows = await query.get();
    return rows
        .map((row) => OrdemComCliente(
              ordem: row.readTable(ordensServico),
              cliente: row.readTable(clientes),
            ))
        .toList();
  }

  /// Retorna todas as OS de um cliente específico.
  Future<List<OrdemDeServico>> listarOrdensPorCliente(int clienteId) =>
      (select(ordensServico)
            ..where((t) => t.clienteId.equals(clienteId))
            ..orderBy([(t) => OrderingTerm.desc(t.dataEntrada)]))
          .get();

  // ---------------------------------------------------------------------------
  // REGRAS DA LOJA — ORÇAMENTO, PAGAMENTO E ENTREGA
  //
  // Cada operação relê a OS e grava tudo na mesma transação. Se outro aparelho
  // mudou a OS enquanto a tela estava aberta, a regra barra a gravação em vez
  // de apagar o que o outro fez.
  // ---------------------------------------------------------------------------

  /// A última vez que o cliente aprovou, ou recusou, um valor.
  Future<Aprovacao?> ultimaResposta(int ordemId, {required bool aprovado}) =>
      (select(aprovacoes)
            ..where((t) =>
                t.ordemId.equals(ordemId) & t.aprovado.equals(aprovado))
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<Pagamento>> listarPagamentos(int ordemId) =>
      (select(pagamentos)
            ..where((t) => t.ordemId.equals(ordemId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  /// Guarda o diagnóstico e o valor enquanto o cliente não responde.
  Future<void> salvarProposta(
    int ordemId, {
    required String servico,
    required int valorCentavos,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaResponder(status: ordem.status));
        await _gravarOrdem(
          ordemId,
          OrdensServicoCompanion(
            servicoExecutado: Value(servico),
            valor: Value(valorCentavos / 100),
          ),
        );
      });

  /// O orçamento aprovado vira OS, com o mesmo número.
  Future<void> aprovarOrcamento(
    int ordemId, {
    required String servico,
    required int valorCentavos,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaResponder(status: ordem.status));
        await _guardarResposta(
          ordemId,
          origem: OrigemResposta.orcamento,
          aprovado: true,
          servico: servico,
          valorCentavos: valorCentavos,
        );
        await _gravarOrdem(
          ordemId,
          OrdensServicoCompanion(
            tipoRegistro: const Value(TipoRegistro.os),
            status: const Value(StatusOrdem.emManutencao),
            servicoExecutado: Value(servico),
            valor: Value(valorCentavos / 100),
          ),
        );
      });

  /// Recusa não é cobrada. O valor orçado fica guardado em [aprovacoes].
  Future<void> recusarOrcamento(
    int ordemId, {
    required String diagnostico,
    int? valorCentavos,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaResponder(status: ordem.status));
        await _guardarResposta(
          ordemId,
          origem: OrigemResposta.orcamento,
          aprovado: false,
          servico: diagnostico,
          valorCentavos: valorCentavos,
        );
        await _gravarOrdem(
          ordemId,
          OrdensServicoCompanion(
            status: const Value(StatusOrdem.aguardandoRetirada),
            servicoExecutado: Value('Orçamento Recusado: $diagnostico'),
            valor: const Value(0),
          ),
        );
      });

  /// Registra que o cliente aprovou outro valor durante o conserto.
  Future<void> aprovarNovoValor(
    int ordemId, {
    required String servico,
    required int valorCentavos,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaMudarValor(status: ordem.status));
        await _guardarResposta(
          ordemId,
          origem: OrigemResposta.novoValor,
          aprovado: true,
          servico: servico,
          valorCentavos: valorCentavos,
        );
        await _gravarOrdem(
          ordemId,
          OrdensServicoCompanion(
            tipoRegistro: const Value(TipoRegistro.os),
            servicoExecutado: Value(servico),
            valor: Value(valorCentavos / 100),
          ),
        );
      });

  /// Termina o conserto e deixa o aparelho pronto para retirada.
  Future<void> concluirReparo(
    int ordemId, {
    required String servico,
    required int valorCentavos,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaMudarValor(status: ordem.status));
        final aprovacao = await ultimaResposta(ordemId, aprovado: true);
        final aprovado = aprovacao?.valorCentavos ?? 0;
        if (precisaNovaAprovacao(
          valorCentavos: valorCentavos,
          aprovadoCentavos: aprovado,
        )) {
          throw RegraException(
            'O cliente aprovou ${formatarReais(aprovado)}. '
            'Para cobrar mais, registre a nova aprovação.',
          );
        }
        await _gravarOrdem(
          ordemId,
          OrdensServicoCompanion(
            status: const Value(StatusOrdem.aguardandoRetirada),
            servicoExecutado: Value(servico),
            valor: Value(valorCentavos / 100),
          ),
        );
      });

  /// Troca de status pelos botões da tela, só nos casos em que a regra deixa.
  Future<void> mudarStatus(int ordemId, String novo) => transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaMudarStatus(
          tipo: ordem.tipoRegistro,
          atual: ordem.status,
          novo: novo,
        ));
        var mudanca = OrdensServicoCompanion(status: Value(novo));
        if (novo == StatusOrdem.pendente) {
          // Orçamento reaberto volta com o diagnóstico e o valor de antes.
          final recusa = await ultimaResposta(ordemId, aprovado: false);
          if (recusa != null) {
            final orcado = recusa.valorCentavos;
            mudanca = mudanca.copyWith(
              servicoExecutado: Value(recusa.servico),
              valor: Value(orcado == null ? null : orcado / 100),
            );
          }
        }
        await _gravarOrdem(ordemId, mudanca);
      });

  Future<void> registrarPagamento(
    int ordemId, {
    required int valorCentavos,
    required FormaPagamento forma,
  }) =>
      transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaPagar(
          status: ordem.status,
          valorCentavos: valorCentavos,
          saldo: calcularSaldo(ordem, await listarPagamentos(ordemId)),
        ));
        await into(pagamentos).insert(
          PagamentosCompanion.insert(
            ordemId: ordemId,
            valorCentavos: valorCentavos,
            forma: forma,
            dataPagamento: DateTime.now(),
          ),
        );
      });

  /// Corrige um pagamento errado ou devolvido, enquanto o aparelho está na loja.
  Future<void> excluirPagamento(Pagamento pagamento) => transaction(() async {
        final ordem = await _buscarOrdem(pagamento.ordemId);
        if (StatusOrdem.normalizar(ordem.status) == StatusOrdem.concluido) {
          throw const RegraException('Este aparelho já foi entregue.');
        }
        await delete(pagamentos).delete(pagamento);
      });

  Future<void> entregarAparelho(int ordemId) => transaction(() async {
        final ordem = await _buscarOrdem(ordemId);
        _exigir(impedimentoParaEntregar(
          status: ordem.status,
          saldo: calcularSaldo(ordem, await listarPagamentos(ordemId)),
        ));
        await _gravarOrdem(
          ordemId,
          const OrdensServicoCompanion(status: Value(StatusOrdem.concluido)),
        );
      });

  Future<OrdemDeServico> _buscarOrdem(int id) async {
    final ordem = await (select(ordensServico)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (ordem == null) {
      throw const RegraException('Esta OS não existe mais.');
    }
    return ordem;
  }

  Future<void> _gravarOrdem(int id, OrdensServicoCompanion mudanca) =>
      (update(ordensServico)..where((t) => t.id.equals(id))).write(mudanca);

  Future<void> _guardarResposta(
    int ordemId, {
    required OrigemResposta origem,
    required bool aprovado,
    required String servico,
    required int? valorCentavos,
  }) =>
      into(aprovacoes).insert(
        AprovacoesCompanion.insert(
          ordemId: ordemId,
          origem: origem,
          aprovado: aprovado,
          servico: servico,
          valorCentavos: Value(valorCentavos),
          dataResposta: DateTime.now(),
        ),
      );

  static void _exigir(String? impedimento) {
    if (impedimento != null) throw RegraException(impedimento);
  }

  // ---------------------------------------------------------------------------
  // INTELIGÊNCIA DE ESTOQUE — AGRUPAMENTO
  // ---------------------------------------------------------------------------

  /// Agrupa as OS por modelo e conta as ocorrências de cada um, ordenado decrescentemente.
  Future<List<ModeloVolume>> obterVolumePorModelo() async {
    final countExpr = ordensServico.id.count();
    final query = selectOnly(ordensServico)
      ..addColumns([ordensServico.marcaModelo, countExpr])
      ..groupBy([ordensServico.marcaModelo])
      ..orderBy([OrderingTerm.desc(countExpr)]);

    final rows = await query.get();
    return rows.map((row) {
      return ModeloVolume(
        marcaModelo: row.read(ordensServico.marcaModelo) ?? 'Desconhecido',
        volume: row.read(countExpr) ?? 0,
      );
    }).toList();
  }
}

class ModeloVolume {
  final String marcaModelo;
  final int volume;

  ModeloVolume({required this.marcaModelo, required this.volume});
}

// =============================================================================
// DATA CLASS AUXILIAR — Ordem + Cliente (resultado do JOIN)
// =============================================================================
class OrdemComCliente {
  final OrdemDeServico ordem;
  final Cliente cliente;

  OrdemComCliente({required this.ordem, required this.cliente});

  /// O aparelho em uma linha: "iPhone 13 - Azul (128GB)".
  String get nomeAparelho => ordem.marcaModelo;
}

extension ValorEmCentavos on OrdemDeServico {
  /// Vazio enquanto o orçamento não tem preço.
  int? get valorCentavos => valor == null ? null : centavosDeReais(valor!);
}

/// Quanto a OS custa e quanto já foi pago.
SaldoOrdem calcularSaldo(OrdemDeServico ordem, List<Pagamento> pagamentos) =>
    SaldoOrdem(
      totalCentavos: ordem.valorCentavos ?? 0,
      pagoCentavos: pagamentos.fold(0, (soma, p) => soma + p.valorCentavos),
    );

// =============================================================================
// CONEXÃO COM O BANCO
// =============================================================================
LazyDatabase _abrirConexao() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'gestor_os.db');
    return NativeDatabase(File(path));
  });
}
