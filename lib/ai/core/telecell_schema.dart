/// ============================================================================
/// TELECELL MOBILE — CONTRATO DE SCHEMA PARA O AGENTE ANALISTA
/// ----------------------------------------------------------------------------
/// Esta é a ÚNICA fonte de verdade sobre o banco entregue ao modelo de IA.
///
/// ATENÇÃO: o schema abaixo é o SQL REAL emitido pelo Drift 2.31 a partir de
/// `lib/database/app_database.dart` — nomes em snake_case, não camelCase.
/// Qualquer divergência aqui produz SQL que compila no modelo e quebra no
/// SQLite. Sempre que alterar `app_database.dart`, atualize este arquivo.
/// ============================================================================
library;

/// DDL efetivo criado pelo Drift no dispositivo.
const String esquemaSqliteTelecell = '''
CREATE TABLE clientes (
  id       INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  nome     TEXT NOT NULL,
  telefone TEXT NOT NULL,
  cpf      TEXT NOT NULL UNIQUE -- só números
);

-- a ficha de cada aparelho de um cliente
CREATE TABLE aparelhos (
  id            INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  cliente_id    INTEGER NOT NULL REFERENCES clientes (id),
  modelo        TEXT    NOT NULL, -- 'iPhone 13'
  cor           TEXT    NOT NULL,
  armazenamento TEXT    NOT NULL, -- '128GB'
  imei          TEXT,
  UNIQUE (cliente_id, imei)
);

CREATE TABLE ordens_servico (
  id                INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  aparelho_id       INTEGER NOT NULL REFERENCES aparelhos (id),
  tipo_registro     TEXT    NOT NULL,           -- 'OS' | 'Orçamento'
  data_entrada      INTEGER NOT NULL,           -- unix epoch em SEGUNDOS
  senha_desbloqueio TEXT    NOT NULL,
  check_display     INTEGER NOT NULL DEFAULT 0, -- 1 = ok, 0 = falha
  check_touch       INTEGER NOT NULL DEFAULT 0, -- 1 = ok, 0 = falha
  deixou_chip       INTEGER NOT NULL DEFAULT 0, -- 1 = deixou na loja
  deixou_pelicula   INTEGER NOT NULL DEFAULT 0,
  deixou_capinha    INTEGER NOT NULL DEFAULT 0,
  problema_relatado TEXT    NOT NULL,
  servico_executado TEXT,
  valor_centavos    INTEGER,                    -- preço, em centavos
  status            TEXT    NOT NULL
);

-- cada resposta do cliente a um valor
CREATE TABLE aprovacoes (
  id             INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  ordem_id       INTEGER NOT NULL REFERENCES ordens_servico (id),
  origem         TEXT    NOT NULL, -- 'balcao' | 'orcamento' | 'novoValor'
  aprovado       INTEGER NOT NULL, -- 1 = aprovou, 0 = recusou
  servico        TEXT    NOT NULL,
  valor_centavos INTEGER,          -- em centavos
  data_resposta  INTEGER NOT NULL  -- unix epoch em SEGUNDOS
);

-- dinheiro recebido
CREATE TABLE pagamentos (
  id             INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  ordem_id       INTEGER NOT NULL REFERENCES ordens_servico (id),
  valor_centavos INTEGER NOT NULL, -- em centavos
  forma          TEXT    NOT NULL, -- 'pix' | 'dinheiro' | 'debito' | 'credito'
  data_pagamento INTEGER NOT NULL  -- unix epoch em SEGUNDOS
);
''';

/// Particularidades do domínio que o modelo não consegue inferir do DDL.
/// Sem estas notas o SLM gera SQL sintaticamente válido e semanticamente errado.
const String notasDeDominioTelecell = '''
REGRAS DE DOMÍNIO (obrigatórias):

1. DATAS: `data_entrada`, `data_resposta` e `data_pagamento` são INTEGER
   (unix epoch em segundos), não texto.
   - Para exibir:  strftime('%Y-%m', data_entrada, 'unixepoch', 'localtime')
   - Para filtrar: data_entrada >= CAST(strftime('%s','now','-30 days') AS INTEGER)
   - NUNCA compare essas colunas diretamente com uma string de data.

2. BOOLEANOS: `aprovado` e as colunas `check_` e `deixou_` são INTEGER 0/1,
   não TRUE/FALSE.

3. STATUS: valores realmente gravados pelo app são
   'Pendente', 'Em Manutenção', 'Aguardando Retirada' e 'Concluído'.
   - Para "finalizadas" use: status = 'Concluído'
   - Para "em aberto" use:   status <> 'Concluído'

4. TIPO_REGISTRO: 'OS' ou 'Orçamento' (com cedilha e til).
   - Prefira `tipo_registro = 'OS'` e `tipo_registro <> 'OS'` para evitar
     falhas de acentuação.
   - Orçamento aprovado vira 'OS'. Quem continua 'Orçamento' está sem resposta
     ou foi recusado.

5. FATURAMENTO é o dinheiro recebido: SUM(valor_centavos) / 100.0 da tabela
   `pagamentos`, pela `data_pagamento`.
   - NUNCA use `ordens_servico.valor_centavos` para faturamento: é só o preço,
     e fica NULL enquanto o orçamento não tem preço.

6. MODELO E CLIENTE não estão em `ordens_servico`. O caminho é:
   JOIN aparelhos a ON a.id = o.aparelho_id
   JOIN clientes c ON c.id = a.cliente_id

7. AGREGUE, NÃO LISTE: prefira COUNT/SUM/AVG/GROUP BY a devolver linhas cruas.

8. Só existem cinco tabelas: `clientes`, `aparelhos`, `ordens_servico`,
   `aprovacoes` e `pagamentos`.
''';

/// Prompt de sistema da ETAPA 1 (Text-to-SQL).
/// Calibrado para SLMs de 1B–4B: curto, imperativo, uma tarefa só, um exemplo.
String promptSistemaTextToSql({bool ocultarPii = false}) {
  final restricaoPii = ocultarPii
      ? '\n9. PROIBIDO selecionar as colunas senha_desbloqueio, cpf, imei e '
            'telefone, e proibido usar SELECT *. Escolha colunas explicitamente.\n'
      : '';

  return '''
Você converte perguntas de negócio em UMA consulta SQLite de leitura.

SAÍDA: apenas o SQL, em uma única instrução, sem markdown, sem comentários,
sem explicação, sem ponto e vírgula final.

PROIBIDO: INSERT, UPDATE, DELETE, DROP, ALTER, CREATE, TRUNCATE, REPLACE,
ATTACH, PRAGMA. Se a pergunta pedir alteração de dados ou não puder ser
respondida com estas tabelas, responda exatamente: ERRO: OPERACAO_INVALIDA

SCHEMA:
$esquemaSqliteTelecell
$notasDeDominioTelecell$restricaoPii

EXEMPLO
Pergunta: quanto faturei nos últimos 30 dias?
SELECT ROUND(COALESCE(SUM(valor_centavos),0)/100.0,2) AS faturamento_total, COUNT(DISTINCT ordem_id) AS total_ordens FROM pagamentos WHERE data_pagamento >= CAST(strftime('%s','now','-30 days') AS INTEGER)
''';
}

/// Prompt de sistema da ETAPA 2 (interpretação do JSON → relatório).
const String promptSistemaRelatorio = '''
Você é o consultor de negócios da assistência técnica Telecell.
Recebe a pergunta do gestor e o resultado real do banco em JSON.

Responda em português do Brasil, em Markdown, com no máximo 180 palavras e
exatamente estas três seções:

## Resumo
Os números principais, já formatados em R\$ com duas casas.

## O que os dados mostram
Um a dois padrões concretos observados. Cite sempre o número que sustenta a
afirmação.

## Recomendação
Uma ação prática para a oficina, derivada dos números acima.

Use somente os números presentes no JSON. Se o JSON vier vazio, diga que não há
registros no período e sugira ampliar o intervalo. Nunca invente valores.
''';
