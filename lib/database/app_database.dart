import 'package:drift/drift.dart';

import '../regras/atendimento.dart';
import '../regras/dinheiro.dart';
import '../regras/identificacao.dart';

part 'app_database.g.dart';

// =============================================================================
// TABELA: Clientes
// =============================================================================
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get telefone => text()();

  // Só números, para o mesmo CPF não entrar duas vezes (ver [normalizarCpf])
  TextColumn get cpf => text().unique()();
}

// =============================================================================
// TABELA: Aparelhos — a ficha de cada aparelho de um cliente. Todos os
// consertos do mesmo aparelho apontam para ela.
// =============================================================================
class Aparelhos extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Chave estrangeira -> Clientes.id
  IntColumn get clienteId => integer().references(Clientes, #id)();

  TextColumn get modelo => text()();
  TextColumn get cor => text()();
  TextColumn get armazenamento => text()();

  // Opcional. Pode se repetir em outro cliente, porque o aparelho é vendido
  TextColumn get imei => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {clienteId, imei},
      ];
}

// =============================================================================
// TABELA: OrdensServico
// =============================================================================
@DataClassName('OrdemDeServico')
class OrdensServico extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Chave estrangeira -> Aparelhos.id. O cliente é o dono do aparelho
  IntColumn get aparelhoId => integer().references(Aparelhos, #id)();

  TextColumn get tipoRegistro => text()();
  DateTimeColumn get dataEntrada => dateTime()();
  TextColumn get senhaDesbloqueio => text()();
  BoolColumn get checkDisplay => boolean().withDefault(const Constant(false))();
  BoolColumn get checkTouch => boolean().withDefault(const Constant(false))();
  BoolColumn get deixouChip => boolean().withDefault(const Constant(false))();
  BoolColumn get deixouPelicula => boolean().withDefault(const Constant(false))();
  BoolColumn get deixouCapinha => boolean().withDefault(const Constant(false))();
  TextColumn get problemaRelatado => text()();
  TextColumn get servicoExecutado => text().nullable()();

  // Vazio enquanto o orçamento não tem preço
  IntColumn get valorCentavos => integer().nullable()();

  TextColumn get status => text()();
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
// TABELA: Perfis — quem entra no sistema. Só o dono cria, e só existe um dono.
// =============================================================================
@DataClassName('Perfil')
class Perfis extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();

  // O nome sem diferença de maiúscula e espaço, para não haver dois iguais
  TextColumn get chave => text().unique()();

  BoolColumn get dono => boolean().withDefault(const Constant(false))();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();

  // Só o resumo da senha: dele não dá para voltar à senha
  TextColumn get senhaResumo => text()();
}

// =============================================================================
// TABELA: Acessos — onde cada perfil está aberto. A chave é o perfil, então
// ele nunca fica aberto em dois aparelhos.
// =============================================================================
class Acessos extends Table {
  IntColumn get perfilId => integer().references(Perfis, #id)();
  TextColumn get bilheteResumo => text().unique()();
  TextColumn get aparelho => text()();
  DateTimeColumn get desde => dateTime()();

  @override
  Set<Column> get primaryKey => {perfilId};
}

// =============================================================================
// TABELA: Registros — quem fez cada coisa. Só recebe linhas novas.
// =============================================================================
class Registros extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Sem chave estrangeira: o registro continua depois que a OS é apagada.
  // Vazio quando não é sobre uma OS
  IntColumn get ordemId => integer().nullable()();

  // Chave estrangeira -> Perfis.id
  IntColumn get perfilId => integer().references(Perfis, #id)();

  TextColumn get acao => text()();

  // O que foi apagado aparece só para o dono
  BoolColumn get soDono => boolean().withDefault(const Constant(false))();
  DateTimeColumn get quando => dateTime()();
}

// =============================================================================
// CLASSE DO BANCO DE DADOS
// =============================================================================
@DriftDatabase(tables: [
  Clientes,
  Aparelhos,
  OrdensServico,
  Aprovacoes,
  Pagamentos,
  Perfis,
  Acessos,
  Registros,
])
class AppDatabase extends _$AppDatabase {
  static late AppDatabase _instance;

  factory AppDatabase() => _instance;

  /// Quem abre o arquivo é o programa: aqui não entra nada que só exista no
  /// Flutter, para o servidor usar as mesmas tabelas e regras.
  AppDatabase.comConexao(super.conexao);

  /// O banco que `AppDatabase()` devolve. Só o Analista de IA, parado até a
  /// etapa 6, usa isto: as telas falam com o servidor pela `Loja`.
  static set atual(AppDatabase banco) => _instance = banco;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // O SQLite só confere as chaves estrangeiras quando isto é ligado.
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  // ---------------------------------------------------------------------------
  // CLIENTES — CRUD
  // ---------------------------------------------------------------------------

  /// Insere um novo cliente e retorna o ID gerado. Só existe um por CPF.
  Future<int> inserirCliente(ClientesCompanion cliente) => transaction(() async {
        await _exigirCpfLivre(cliente.cpf.value);
        return into(clientes).insert(
          cliente.copyWith(cpf: Value(normalizarCpf(cliente.cpf.value))),
        );
      });

  /// Retorna todos os clientes ordenados por nome.
  Future<List<Cliente>> listarClientes() =>
      (select(clientes)..orderBy([(t) => OrderingTerm.asc(t.nome)])).get();

  /// Busca clientes pelo nome (busca parcial, case-insensitive).
  Future<List<Cliente>> buscarClientesPorNome(String nome) =>
      (select(clientes)
            ..where((t) => t.nome.lower().like('%${nome.toLowerCase()}%')))
          .get();

  /// O cliente com este CPF, escrito com ou sem pontuação.
  Future<Cliente?> buscarClientePorCpf(String cpf) =>
      (select(clientes)..where((t) => t.cpf.equals(normalizarCpf(cpf))))
          .getSingleOrNull();

  Future<void> _exigirCpfLivre(String cpf, {int? donoId}) async {
    final dono = await buscarClientePorCpf(cpf);
    if (dono != null && dono.id != donoId) {
      throw RegraException('Este CPF já é de ${dono.nome}.');
    }
  }

  /// Atualiza os dados de um cliente existente.
  ///
  /// [antes] é o cadastro que a pessoa estava vendo. Se ele mudou em outro
  /// aparelho, nada é gravado.
  Future<bool> atualizarCliente(Cliente cliente, {Cliente? antes}) =>
      transaction(() async {
        final atual = await (select(clientes)
              ..where((t) => t.id.equals(cliente.id)))
            .getSingleOrNull();
        if (atual == null) {
          throw const RegraException('Este cliente não está mais no cadastro.');
        }
        if (antes != null && atual != antes) throw CadastroMudou(atual);
        await _exigirCpfLivre(cliente.cpf, donoId: cliente.id);
        return update(clientes)
            .replace(cliente.copyWith(cpf: normalizarCpf(cliente.cpf)));
      });

  /// Exclui um cliente por ID.
  Future<int> excluirCliente(int id) =>
      (delete(clientes)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // APARELHOS
  // ---------------------------------------------------------------------------

  /// Os modelos que a loja já atendeu, em ordem alfabética.
  Future<List<String>> listarModelos() {
    final query = selectOnly(aparelhos, distinct: true)
      ..addColumns([aparelhos.modelo])
      ..orderBy([OrderingTerm.asc(aparelhos.modelo.collate(Collate.noCase))]);
    return query.map((linha) => linha.read(aparelhos.modelo)!).get();
  }

  /// Retorna o ID da ficha. Modelo, cor e armazenamento de um aparelho que já
  /// tem ficha não mudam aqui: só o IMEI que faltava é completado.
  Future<int> _guardarAparelho(AparelhosCompanion aparelho) async {
    final imei = aparelho.imei.value;
    if (!aparelho.id.present) {
      await _exigirImeiLivre(aparelho.clienteId.value, imei);
      return into(aparelhos).insert(aparelho.copyWith(
        modelo: Value(await _nomeDoModelo(aparelho.modelo.value)),
      ));
    }

    final ficha = await (select(aparelhos)
          ..where((t) => t.id.equals(aparelho.id.value)))
        .getSingleOrNull();
    if (ficha == null) {
      throw const RegraException('Este aparelho não está mais no cadastro.');
    }
    if (imei != null && ficha.imei == null) {
      await _exigirImeiLivre(ficha.clienteId, imei);
      await update(aparelhos).replace(ficha.copyWith(imei: Value(imei)));
    } else if (imei != null && ficha.imei != imei) {
      throw RegraException('Este aparelho já tem o IMEI ${ficha.imei}.');
    }
    return ficha.id;
  }

  /// Maiúscula e espaço não criam outro modelo: vale a primeira escrita.
  Future<String> _nomeDoModelo(String digitado) async {
    final chave = chaveModelo(digitado);
    return (await listarModelos()).firstWhere(
      (modelo) => chaveModelo(modelo) == chave,
      orElse: () => arrumarTexto(digitado),
    );
  }

  /// Dois aparelhos do mesmo cliente com o mesmo IMEI são um só.
  Future<void> _exigirImeiLivre(int clienteId, String? imei) async {
    if (imei == null) return;
    final outro = await (select(aparelhos)
          ..where((t) => t.clienteId.equals(clienteId) & t.imei.equals(imei)))
        .getSingleOrNull();
    if (outro != null) {
      throw RegraException('Este IMEI já é do ${outro.nome}, deste cliente.');
    }
  }

  // ---------------------------------------------------------------------------
  // ORDENS DE SERVIÇO — CRUD
  // ---------------------------------------------------------------------------

  /// Insere uma nova OS e retorna o ID gerado.
  ///
  /// O [aparelho] com ID já tem ficha. Sem ID, a ficha nova entra junto com a
  /// OS: ou são gravadas as duas, ou nenhuma.
  ///
  /// Na OS aberta direto no balcão, o valor combinado já conta como aprovado.
  Future<int> inserirOrdem(
    OrdensServicoCompanion ordem, {
    required AparelhosCompanion aparelho,
  }) =>
      transaction(() async {
        final aparelhoId = await _guardarAparelho(aparelho);
        final id = await into(ordensServico)
            .insert(ordem.copyWith(aparelhoId: Value(aparelhoId)));
        if (ordem.tipoRegistro.value == TipoRegistro.os) {
          await _guardarResposta(
            id,
            origem: OrigemResposta.balcao,
            aprovado: true,
            servico: ordem.servicoExecutado.value ?? '',
            valorCentavos: ordem.valorCentavos.value ?? 0,
          );
        }
        return id;
      });

  /// Exclui uma OS por ID. Com pagamento não pode: o dinheiro já entrou no
  /// faturamento. A ficha do aparelho sai junto se esta era a única OS dele.
  Future<void> excluirOrdem(int id) => transaction(() async {
        final ordem = await _buscarOrdem(id);
        if ((await listarPagamentos(id)).isNotEmpty) {
          throw const RegraException(
            'Esta OS tem pagamentos e não pode ser apagada.',
          );
        }
        await (delete(aprovacoes)..where((t) => t.ordemId.equals(id))).go();
        await (delete(ordensServico)..where((t) => t.id.equals(id))).go();

        final outra = await (select(ordensServico)
              ..where((t) => t.aparelhoId.equals(ordem.aparelhoId))
              ..limit(1))
            .getSingleOrNull();
        if (outra == null) {
          await (delete(aparelhos)..where((t) => t.id.equals(ordem.aparelhoId)))
              .go();
        }
      });

  // ---------------------------------------------------------------------------
  // ORDENS DE SERVIÇO — QUERIES COM JOIN
  // ---------------------------------------------------------------------------

  /// Retorna as OS com o aparelho e o cliente (JOIN Aparelhos e Clientes), da
  /// mais nova para a mais antiga. Com [clienteId], só as dele.
  Future<List<OrdemComCliente>> listarOrdensComCliente({int? clienteId}) async {
    final query = select(ordensServico).join([
      innerJoin(aparelhos, aparelhos.id.equalsExp(ordensServico.aparelhoId)),
      innerJoin(clientes, clientes.id.equalsExp(aparelhos.clienteId)),
    ])
      ..orderBy([
        OrderingTerm.desc(ordensServico.dataEntrada),
        OrderingTerm.desc(ordensServico.id),
      ]);
    if (clienteId != null) query.where(clientes.id.equals(clienteId));

    final rows = await query.get();
    return rows
        .map((row) => OrdemComCliente(
              ordem: row.readTable(ordensServico),
              aparelho: row.readTable(aparelhos),
              cliente: row.readTable(clientes),
            ))
        .toList();
  }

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
            valorCentavos: Value(valorCentavos),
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
            valorCentavos: Value(valorCentavos),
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
            valorCentavos: const Value(0),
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
            valorCentavos: Value(valorCentavos),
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
            valorCentavos: Value(valorCentavos),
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
            mudanca = mudanca.copyWith(
              servicoExecutado: Value(recusa.servico),
              valorCentavos: Value(recusa.valorCentavos),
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
        if (ordem.status == StatusOrdem.concluido) {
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

  /// Agrupa as OS por modelo e conta as ocorrências de cada um, ordenado
  /// decrescentemente. Cor e armazenamento não separam o modelo.
  Future<List<ModeloVolume>> obterVolumePorModelo() async {
    final countExpr = ordensServico.id.count();
    final query = selectOnly(ordensServico).join([
      innerJoin(aparelhos, aparelhos.id.equalsExp(ordensServico.aparelhoId)),
    ])
      ..addColumns([aparelhos.modelo, countExpr])
      ..groupBy([aparelhos.modelo])
      ..orderBy([OrderingTerm.desc(countExpr)]);

    final rows = await query.get();
    return rows.map((row) {
      return ModeloVolume(
        modelo: row.read(aparelhos.modelo) ?? 'Desconhecido',
        volume: row.read(countExpr) ?? 0,
      );
    }).toList();
  }
}

/// O cadastro do cliente mudou em outro aparelho enquanto a tela estava aberta.
class CadastroMudou extends RegraException {
  final Cliente atual;

  CadastroMudou(this.atual)
      : super('Este cadastro mudou em outro aparelho. Agora está assim: '
            '${atual.nome}, telefone ${atual.telefone}, '
            'CPF ${formatarCpf(atual.cpf)}. Para trocar pelo que você digitou, '
            'salve de novo.');
}

class ModeloVolume {
  final String modelo;
  final int volume;

  ModeloVolume({required this.modelo, required this.volume});
}

// =============================================================================
// DATA CLASS AUXILIAR — Ordem + Aparelho + Cliente (resultado do JOIN)
// =============================================================================
class OrdemComCliente {
  final OrdemDeServico ordem;
  final Aparelho aparelho;
  final Cliente cliente;

  OrdemComCliente({
    required this.ordem,
    required this.aparelho,
    required this.cliente,
  });

  String get nomeAparelho => aparelho.nome;
}

extension NomeDoAparelho on Aparelho {
  /// O aparelho em uma linha: "iPhone 13 - Azul (128GB)".
  String get nome => '$modelo - $cor ($armazenamento)';
}

extension DataDaOrdem on OrdemDeServico {
  /// O dia da entrada: "27/12/2026".
  String get dataCurta =>
      '${dataEntrada.day.toString().padLeft(2, '0')}/'
      '${dataEntrada.month.toString().padLeft(2, '0')}/${dataEntrada.year}';
}

extension CpfDoCliente on Cliente {
  String get cpfFormatado => formatarCpf(cpf);
}

/// Quanto a OS custa e quanto já foi pago.
SaldoOrdem calcularSaldo(OrdemDeServico ordem, List<Pagamento> pagamentos) =>
    SaldoOrdem(
      totalCentavos: ordem.valorCentavos ?? 0,
      pagoCentavos: pagamentos.fold(0, (soma, p) => soma + p.valorCentavos),
    );
