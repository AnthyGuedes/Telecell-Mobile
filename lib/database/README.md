# 🗄️ Documentação do Banco de Dados — Telecell Mobile

Esta documentação detalha a arquitetura, estrutura de tabelas, relacionamentos, queries e padrões de persistência utilizados na camada de dados do **Telecell Mobile**.

---

## 🛠️ Tecnologias e Padrões de Design

- **ORM / Query Builder:** [Drift (anteriormente Moor)](https://drift.simonbinder.eu/) — Versão `^2.14.0`
- **Engine Relacional:** SQLite nativo via `sqlite3_flutter_libs` (`^0.5.15`)
- **Localização de Arquivo:** `dados/telecell.db`, ao lado do `telecell.exe`. Com `dart run`, `build/dados/telecell.db`
- **Quem abre:** só o servidor (`lib/servidor/arquivo.dart`), em modo WAL. As telas falam com ele por `lib/dados/loja.dart`

---

## 📐 Tabelas

As colunas, os tipos e o diagrama ficam em um lugar só: o [dicionário de tabelas do README principal](../../README.md#-dicionário-de-tabelas-no-sqlite).

| Tabela | Guarda | Aponta para |
| :--- | :--- | :--- |
| `Clientes` | Nome, telefone e CPF | — |
| `Aparelhos` | A ficha de cada aparelho: modelo, cor, armazenamento e IMEI | `Clientes` |
| `OrdensServico` | Cada OS ou orçamento | `Aparelhos` |
| `Aprovacoes` | Cada resposta do cliente a um valor | `OrdensServico` |
| `Pagamentos` | Cada valor recebido | `OrdensServico` |
| `Perfis` | Quem pode entrar | — |
| `Acessos` | O aparelho em que cada perfil está aberto | `Perfis` |
| `Registros` | Quem fez cada coisa | `Perfis` |

---

## 🔒 O que a camada de dados garante

- **Um cadastro por CPF.** O CPF é gravado só com números, então "000.000.000-00" e "00000000000" são o mesmo.
- **O mesmo IMEI não se repete no mesmo cliente.** Em outro cliente pode, porque o aparelho pode ser vendido.
- **OS e ficha andam juntas.** A ficha nova entra na mesma transação da OS (ou são gravadas as duas, ou nenhuma) e sai com a única OS dela.
- **A ficha não muda de modelo nem de cor.** Uma nova OS só completa o IMEI que faltava.
- **Dinheiro em centavos inteiros,** em todas as tabelas.
- **`Aprovacoes` só recebe linhas novas,** então guarda o histórico do que foi combinado. Elas só saem se a OS for apagada.
- **As chaves estrangeiras são conferidas:** o `beforeOpen` liga o `PRAGMA foreign_keys`, que no SQLite vem desligado.

As regras da loja ficam em [`lib/regras/`](../regras/), sem depender de tela nem de banco. Aprovar, recusar, receber e entregar são operações do `AppDatabase`: cada uma relê a OS e grava na mesma transação.

---

## 🔍 Queries & Métodos Notáveis (`AppDatabase`)

### 1. Consultas com JOIN (`OrdemComCliente`)
O Drift permite mapear junções de tabelas para objetos compostos auxiliares:

```dart
class OrdemComCliente {
  final OrdemDeServico ordem;
  final Aparelho aparelho;
  final Cliente cliente;
}
```

- **`listarOrdensComCliente({int? clienteId})`**: Junta `OrdensServico`, `Aparelhos` e `Clientes`, da entrada mais nova para a mais antiga. Com `clienteId`, traz só as OS dele.

### 2. Agrupamento BI — Inteligência de Estoque (`ModeloVolume`)
Query utilizada para calcular o volume de atendimento por modelo e alimentar a **Curva ABC**:

```dart
Future<List<ModeloVolume>> obterVolumePorModelo() async {
  final countExpr = ordensServico.id.count();
  final query = selectOnly(ordensServico).join([
    innerJoin(aparelhos, aparelhos.id.equalsExp(ordensServico.aparelhoId)),
  ])
    ..addColumns([aparelhos.modelo, countExpr])
    ..groupBy([aparelhos.modelo])
    ..orderBy([OrderingTerm.desc(countExpr)]);
  ...
}
```

---

## ⚡ Ciclo de Vida da Conexão e Geração de Código

1. **Definição de Esquema:** As cinco classes de tabela estendem `Table` em `lib/database/app_database.dart`.
2. **Geração Automática (`build_runner`):** O comando `dart run build_runner build` compila o arquivo de extensão `app_database.g.dart`, contendo as classes data (`Cliente`, `Aparelho`, `OrdemDeServico`, `Aprovacao`, `Pagamento`) e os companions (`ClientesCompanion`, `AparelhosCompanion` etc.).
3. **Persistência Assíncrona:** A função `_abrirConexao()` abre ou cria a base SQLite `telecell.db` de forma diferida (*lazy*).

---

## 🔄 Versionamento & Migrações

- **Versão Atual de Schema:** `1`, contada a partir do `telecell.db`.
- Para futuras alterações de estrutura (ex: adição de novas colunas), deve-se incrementar a propriedade `schemaVersion` e acrescentar o `onUpgrade` na propriedade `migration` do `AppDatabase`.
- Mudou uma tabela? Atualize também o dicionário do README principal e o esquema descrito para a IA, em `lib/ai/core/telecell_schema.dart`. O `test/consultas_test.dart` falha se este último ficar diferente do banco.
