import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoo_clientes/ai/core/catalogo_consultas.dart';
import 'package:aoo_clientes/ai/core/sql_guard.dart';
import 'package:aoo_clientes/ai/core/telecell_schema.dart';
import 'package:aoo_clientes/ai/data/read_only_query_runner.dart';
import 'package:aoo_clientes/database/app_database.dart';
import 'package:aoo_clientes/regras/atendimento.dart';

/// Faturamento é o dinheiro recebido, na data de cada pagamento.
void main() {
  late AppDatabase db;
  late int cliente;

  // Cada teste usa bancos em memória separados, então o aviso não se aplica.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.comConexao(NativeDatabase.memory());
    cliente = await db.inserirCliente(ClientesCompanion.insert(
      nome: 'Cliente Teste',
      telefone: '55999990000',
      cpf: '00000000000',
    ));
  });

  tearDown(() => db.close());

  DateTime diasAtras(int dias) => DateTime.now().subtract(Duration(days: dias));

  Future<int> abrir({
    required DateTime entrada,
    String tipo = 'OS',
    int? centavos,
    String cor = 'Azul',
    bool chip = false,
    String status = 'Em Manutenção',
  }) =>
      db.inserirOrdem(
        OrdensServicoCompanion(
          tipoRegistro: Value(tipo),
          dataEntrada: Value(entrada),
          senhaDesbloqueio: const Value(''),
          deixouChip: Value(chip),
          problemaRelatado: const Value('Tela quebrada'),
          valorCentavos: Value(centavos),
          status: Value(tipo == 'OS' ? status : 'Pendente'),
        ),
        aparelho: AparelhosCompanion.insert(
          clienteId: cliente,
          modelo: 'Modelo X',
          cor: cor,
          armazenamento: '128GB',
        ),
      );

  Future<void> receber(int ordem, int centavos, DateTime quando) =>
      db.into(db.pagamentos).insert(PagamentosCompanion.insert(
            ordemId: ordem,
            valorCentavos: centavos,
            forma: FormaPagamento.pix,
            dataPagamento: quando,
          ));

  Future<List<Map<String, Object?>>> consultar(String id) async {
    final consulta = CatalogoConsultas.consultas.firstWhere((c) => c.id == id);
    return (await ReadOnlyQueryRunner(db).executar(consulta.sql)).linhas;
  }

  test('todas as consultas prontas rodam no banco vazio', () async {
    for (final consulta in CatalogoConsultas.consultas) {
      await consultar(consulta.id);
    }
    expect((await consultar('faturamento_30d')).single, {
      'ordens_com_pagamento': 0,
      'faturamento_total': 0.0,
      'ticket_medio': 0.0,
    });
  });

  test('faturamento usa a data do pagamento e ignora o que não foi pago', () async {
    final antiga = await abrir(entrada: diasAtras(40), centavos: 100000);
    await receber(antiga, 30000, diasAtras(35)); // sinal, fora dos 30 dias
    await receber(antiga, 70000, diasAtras(1));
    final nova = await abrir(entrada: diasAtras(2), centavos: 30000);
    await receber(nova, 10000, diasAtras(2));
    await receber(nova, 20000, diasAtras(1));
    await abrir(entrada: diasAtras(1), centavos: 50000, status: 'Aguardando Retirada');

    expect((await consultar('faturamento_30d')).single, {
      'ordens_com_pagamento': 2,
      'faturamento_total': 1000.0,
      'ticket_medio': 500.0,
    });
  });

  test('dois pagamentos na mesma OS não contam o atendimento duas vezes', () async {
    final a = await abrir(entrada: diasAtras(3), centavos: 30000);
    await receber(a, 10000, diasAtras(2));
    await receber(a, 20000, diasAtras(1));
    await abrir(entrada: diasAtras(1), centavos: 50000, cor: 'Preto');

    expect((await consultar('modelos_recorrentes')).single, {
      'modelo': 'Modelo X',
      'volume': 2,
      'receita': 300.0,
    });
    expect((await consultar('top_clientes')).single, {
      'nome': 'Cliente Teste',
      'atendimentos': 2,
      'total_gasto': 300.0,
    });
  });

  test('mês da OS e mês do pagamento são contados separados', () async {
    final id = await abrir(entrada: DateTime(2026, 10, 31, 18), centavos: 50000);
    await receber(id, 20000, DateTime(2026, 10, 31, 18, 5));
    await receber(id, 30000, DateTime(2026, 11, 3, 10));

    expect(await consultar('serie_mensal'), [
      {'mes': '2026-11', 'ordens': 0, 'faturamento': 300.0},
      {'mes': '2026-10', 'ordens': 1, 'faturamento': 200.0},
    ]);
  });

  test('conversão separa aprovado, recusado e sem resposta', () async {
    Future<int> orcar() => abrir(entrada: diasAtras(1), tipo: 'Orçamento');
    Future<void> recusar(int id) =>
        db.recusarOrcamento(id, diagnostico: 'Placa', valorCentavos: 70000);

    // Aprovado por 900 e depois por 1.100: conta uma vez, pelo valor orçado.
    final aprovado = await orcar();
    await db.aprovarOrcamento(aprovado, servico: 'Tela', valorCentavos: 90000);
    await db.aprovarNovoValor(aprovado, servico: 'Tela', valorCentavos: 110000);
    await recusar(await orcar());
    await recusar(await orcar());
    // Recusado e reaberto: volta a esperar resposta.
    final reaberto = await orcar();
    await recusar(reaberto);
    await db.mudarStatus(reaberto, 'Pendente');
    // OS direta no balcão não é orçamento.
    await abrir(entrada: diasAtras(1), centavos: 50000);

    final linhas = {
      for (final l in await consultar('conversao_orcamento'))
        l['situacao']: (l['quantidade'], l['valor_orcado']),
    };
    expect(linhas, {
      'Aprovado': (1, 900.0),
      'Recusado': (2, 1400.0),
      'Aguardando resposta': (1, 700.0),
    });
  });

  test('acessório deixado não separa o mesmo defeito', () async {
    await abrir(entrada: diasAtras(1), chip: true);
    await abrir(entrada: diasAtras(1));
    expect((await consultar('problemas_recorrentes')).single, {
      'problema': 'Tela quebrada',
      'ocorrencias': 2,
    });
  });

  test('o esquema descrito para a IA é igual ao do banco', () async {
    final descrito = AppDatabase.comConexao(NativeDatabase.memory(
      setup: (banco) => banco
        ..execute(esquemaSqliteTelecell)
        ..execute('PRAGMA user_version = ${db.schemaVersion}'),
    ));
    addTearDown(descrito.close);

    Future<Map<String, List<String>>> colunas(AppDatabase banco) async {
      final linhas = await banco.customSelect(
        'SELECT t.name AS tabela, c.name AS coluna, c.type AS tipo, '
        'c."notnull" AS obrigatoria, c.dflt_value AS padrao '
        "FROM sqlite_master t, pragma_table_info(t.name) c "
        "WHERE t.type = 'table' AND t.name <> 'sqlite_sequence'",
      ).get();
      final mapa = <String, List<String>>{};
      for (final linha in linhas.map((l) => l.data)) {
        mapa.putIfAbsent(linha['tabela'] as String, () => []).add(
            '${linha['coluna']} ${linha['tipo']} ${linha['obrigatoria']} ${linha['padrao']}');
      }
      return mapa;
    }

    final real = await colunas(db);
    final paraIa = await colunas(descrito);
    expect(paraIa.keys, containsAll(['clientes', 'aparelhos', 'ordens_servico', 'aprovacoes', 'pagamentos']));

    // Perfis, acessos e registros ficam fora da IA: ela nem sabe que existem.
    expect(real.keys.toSet().difference(paraIa.keys.toSet()), {'perfis', 'acessos', 'registros'});
    expect(paraIa, {for (final tabela in paraIa.keys) tabela: real[tabela]});
    for (final tabela in ['perfis', 'acessos', 'registros']) {
      expect(() => SqlGuard.sanitizar('SELECT * FROM $tabela'), throwsA(isA<SqlGuardException>()));
    }
  });
}
