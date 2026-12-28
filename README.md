# 📱 Telecell Mobile — Gestor de Ordens de Serviço & Inteligência de Estoque

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Drift](https://img.shields.io/badge/Drift_ORM-2.14-blue?style=for-the-badge)
![Version](https://img.shields.io/badge/Vers%C3%A3o-1.1.0%2B2-brightgreen?style=for-the-badge)

O **Telecell Mobile** é um aplicativo mobile de alta performance desenvolvido em **Flutter** para gestão completa de assistência técnica de smartphones, tablets e eletrônicos. O sistema une a operacionalização diária de ordens de serviço (OS) e orçamentos (OC), um módulo de **Inteligência de Estoque (Matriz Curva ABC)** e um **Agente Analista de Dados 100% Local (Text-to-SQL)** para tomada de decisão ágil e segura sem necessidade de internet.

---

## 🎯 Principais Funcionalidades

### 1. 📊 Dashboard Estratégico (Visão Geral)
* **Métricas em Tempo Real:** Indicadores visuais do volume total de serviços, divididos por status (*Pendentes*, *Em Manutenção*, *Aguardando Retirada* e *Concluídos*).
* **Busca Inteligente Unificada:** Campo de busca em tempo real com filtro instantâneo por **Nome do Cliente**, **CPF**, **Modelo do Aparelho** ou **ID da OS**.
* **Navegação por Filtros:** Toque em qualquer card de métrica para filtrar a lista diretamente pela etapa selecionada.
* **Ações Rápidas (Quick Actions):** Atalhos diretos para criação de nova OS, novo Orçamento, consulta de clientes, análise de estoque e Agente IA.

### 2. 📝 Gestão de Ordens de Serviço (OS) & Orçamentos (OC)
* **Diferenciação de Registros:** Suporte nativo para emissão de Ordens de Serviço (OS) e Orçamentos Prévios (OC).
* **Checklist Técnico de Entrada:** Verificação inicial de estado físico do aparelho (teste de Display e Touchscreen), Senha de Desbloqueio, acessórios deixados e IMEI, que é opcional.
* **Fluxo de Status Dinâmico:** Acompanhamento do ciclo de vida do reparo:
  $$\text{Pendente} \longrightarrow \text{Em Manutenção} \longrightarrow \text{Aguardando Retirada} \longrightarrow \text{Concluído}$$
* **Aprovação do Cliente:** O orçamento só sai de *Pendente* aprovado ou recusado. Aprovado, vira OS com o mesmo número; recusado, não é cobrado. Cobrar acima do aprovado exige nova aprovação.
* **Pagamentos e Entrega:** Vários pagamentos por OS, em Pix, dinheiro, débito ou crédito. O aparelho só sai da loja quitado, e o faturamento soma o dinheiro recebido.

### 3. 👥 Gestão de Clientes
* **Cadastro Integrado:** Vinculação automática ou cadastro rápido de clientes no momento da abertura da OS. Existe um cadastro por CPF: o repetido abre o que já existe.
* **Ficha do Aparelho:** Modelo, cor, armazenamento e IMEI ficam em uma ficha. Quando o cliente volta, é só escolher o aparelho, e os consertos dele aparecem juntos.
* **Histórico por Cliente:** Acompanhamento de todos os dispositivos deixados para manutenção por um determinado cliente.

### 4. 🧠 Módulo de Inteligência de Estoque (Análise Curva ABC)
* **Classificação Automática de Peças:** Algoritmo que analisa o histórico de entradas e categoriza os modelos de smartphones em três classes estratégicas:
  * 🟠 **Classe A (Alta Rotatividade):** Modelos mais frequentes. Recomendação de compras em lote (telas, baterias, conectores) com desconto de atacado e estoque de segurança.
  * 🔵 **Classe B (Média Rotatividade):** Demanda moderada. Recomendação de reposição semanal com estoque mínimo controlado (1 a 2 unidades).
  * 🔘 **Classe C (Baixa Rotatividade):** Aparelhos raros/antigos. Recomendação de compras *Just-in-Time* (aquisição sob demanda após aprovação do orçamento).
* **Visualização Gráfica:** Gráfico de barras dinâmico e interativo impulsionado pelo pacote `fl_chart`.

### 5. 🤖 Agente Analista de Dados 100% Local (Text-to-SQL)
> ⏸️ **Em pausa:** a IA no aparelho está desligada nesta versão, porque os pacotes que ela usava impediam o projeto de instalar. O restante do sistema funciona normalmente.

* **Consultas em Linguagem Natural:** Converte perguntas em português (ex: *"Qual foi o meu faturamento no mês?"*) em SQL estritamente em modo de leitura.
* **Execução Offline Segura:** Funciona diretamente no dispositivo com modelo SLM local ou fallback Gemini Cloud.
* **Camada de Proteção `SQLGuard`:** Validação em 6 camadas que impede instruções de escrita (`INSERT`, `UPDATE`, `DELETE`, `DROP`).
* **Documentação Técnica:** Para detalhes completos do módulo, consulte [`DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md`](DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md).

---

## 🛠️ Arquitetura & Tecnologias

O projeto utiliza arquitetura limpa e padrão de projeto reativo *offline-first*, garantindo resposta instantânea e funcionamento sem dependência de conexão externa com a internet.

| Camada / Componente | Tecnologia Utilizada | Descrição |
| :--- | :--- | :--- |
| **Framework UI** | Flutter 3.32+ (Material Design 3) | Componentes visuais estilizados e responsivos. |
| **Linguagem** | Dart | Orientação a objetos e tipagem forte. |
| **Banco de Dados** | Drift (SQLite Native) | ORM persistente para relacional com suporte a joins complexos e queries tipadas. |
| **Agente Inteligente** | Módulo AI Local (em pausa) | Conversão Text-to-SQL com trava de leitura e relatórios Markdown. |
| **Persistência Física** | `sqlite3_flutter_libs` + `path_provider` | Armazenamento local seguro no dispositivo. |
| **Gráficos & BI** | `fl_chart` | Gráficos de barras interativos para análise da curva ABC. |
| **Gerenciamento de Estado** | StatefulWidgets + Reactive Queries | Atualização de UI sincronizada com as operações do banco. |

---

## 📂 Estrutura de Diretórios

```
Telecell-Mobile/
├── DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md # Guia técnico do Agente Analista de Dados
├── android/                 # Projeto nativo Android
├── ios/                     # Projeto nativo iOS
├── lib/                     # Código-fonte principal em Dart
│   ├── ai/                  # Módulo do Agente Analista de Dados (Text-to-SQL)
│   │   ├── config/          # Configurações e preferências de IA
│   │   ├── core/            # SQLGuard, CatalogoConsultas e TelecellSchema
│   │   ├── data/            # Executador de queries somente leitura (Drift)
│   │   ├── engines/         # Motores de IA (SLM Local Gemma / Cloud)
│   │   └── analista_controller.dart # Controlador reativo do agente
│   ├── database/            # Camada de Dados e ORM Drift
│   │   ├── README.md        # Documentação dedicada do esquema de banco de dados
│   │   ├── app_database.dart   # Tabelas (Clientes, Aparelhos, OrdensServico, Aprovacoes, Pagamentos) e Queries
│   │   └── app_database.g.dart # Código gerado automaticamente pelo Drift
│   ├── regras/              # Regras da loja: dinheiro, aprovação, pagamento, entrega e identificação
│   ├── screens/             # Módulos de Interface com o Usuário (UI)
│   │   ├── dashboard_page.dart            # Painel principal e métricas
│   │   ├── cadastro_os_page.dart          # Formulário de criação/edição de OS e OC
│   │   ├── lista_ordens_page.dart         # Listagem unificada de OS e Clientes
│   │   ├── detalhes_os_page.dart          # Aprovação, conserto e entrega de uma OS
│   │   ├── pagamentos_card.dart           # Total, pago e o que falta em uma OS
│   │   ├── inteligencia_estoque_page.dart # Gráficos e recomendações Curva ABC
│   │   ├── analista_ia_page.dart          # Interface de Chat com o Agente Analista
│   │   └── configuracoes_ia_page.dart     # Configurações do motor de IA
│   └── main.dart            # Ponto de entrada do aplicativo e configuração de rotas
├── test/                    # Testes automatizados (inclui sql_guard_test.dart)
├── pubspec.yaml             # Especificação de dependências e metadados
└── README.md                # Documentação principal do projeto
```

---

## 🗄️ Arquitetura & Modelo de Dados do Banco (Drift / SQLite)

> 📘 **Documentação Dedicada do Banco:** Para uma análise detalhada da camada de dados, consulte [`lib/database/README.md`](lib/database/README.md).

O banco de dados relacional foi construído com **Drift ORM** sobre a engine **SQLite** nativa. O acesso aos dados segue o padrão **Singleton** (`AppDatabase`) com inicialização assíncrona (`LazyDatabase`) no diretório de documentos do aplicativo.

### 📋 Dicionário de Tabelas no SQLite

O Drift converte a definição das entidades Dart para identificadores SQL em `snake_case`:

#### 1. Tabela `clientes`
| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador único do cliente |
| `nome` | `TEXT` | `NOT NULL` | Nome completo do cliente |
| `telefone` | `TEXT` | `NOT NULL` | Telefone de contato / WhatsApp |
| `cpf` | `TEXT` | `NOT NULL UNIQUE` | CPF, só com números. Existe um cadastro por CPF |

#### 2. Tabela `aparelhos`
A ficha de cada aparelho de um cliente. Todos os consertos do mesmo aparelho apontam para ela.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador da ficha |
| `cliente_id` | `INTEGER` | `FOREIGN KEY -> clientes(id)` | Dono do aparelho |
| `modelo` | `TEXT` | `NOT NULL` | Modelo (ex: *"iPhone 13"*). Maiúscula e espaço não criam outro: vale a primeira escrita |
| `cor` | `TEXT` | `NOT NULL` | Cor do aparelho |
| `armazenamento` | `TEXT` | `NOT NULL` | Ex: *"128GB"* |
| `imei` | `TEXT` | `NULLABLE` | 15 números, opcional. Não se repete no mesmo cliente, mas pode em outro, porque o aparelho pode ser vendido |

#### 3. Tabela `ordens_servico` (`OrdemDeServico`)
| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Número identificador da OS / Orçamento |
| `aparelho_id` | `INTEGER` | `FOREIGN KEY -> aparelhos(id)` | Aparelho atendido. O cliente é o dono dele |
| `tipo_registro` | `TEXT` | `NOT NULL` | `"OS"` ou `"Orçamento"` (com cedilha) |
| `data_entrada` | `INTEGER` | `NOT NULL` | Data/Hora armazenada em Unix Epoch (segundos) |
| `senha_desbloqueio` | `TEXT` | `NOT NULL` | Senha de acesso para realização de testes |
| `check_display` | `INTEGER` | `DEFAULT 0` | Checklist: Display ok (0 = Não, 1 = Sim) |
| `check_touch` | `INTEGER` | `DEFAULT 0` | Checklist: Touch ok (0 = Não, 1 = Sim) |
| `deixou_chip` | `INTEGER` | `DEFAULT 0` | Deixou o chip na loja (0 = Não, 1 = Sim) |
| `deixou_pelicula` | `INTEGER` | `DEFAULT 0` | Deixou com película (0 = Não, 1 = Sim) |
| `deixou_capinha` | `INTEGER` | `DEFAULT 0` | Deixou com capinha (0 = Não, 1 = Sim) |
| `problema_relatado` | `TEXT` | `NOT NULL` | Defeito relatado pelo cliente |
| `servico_executado` | `TEXT` | `NULLABLE` | Detalhamento do reparo efetuado pelo técnico |
| `valor_centavos` | `INTEGER` | `NULLABLE` | Preço do serviço, em centavos. Vazio enquanto o orçamento não tem preço |
| `status` | `TEXT` | `NOT NULL` | `'Pendente'`, `'Em Manutenção'`, `'Aguardando Retirada'` ou `'Concluído'` |

#### 4. Tabela `aprovacoes`
Cada resposta do cliente a um valor. Só recebe linhas novas, então guarda o histórico.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador da resposta |
| `ordem_id` | `INTEGER` | `FOREIGN KEY -> ordens_servico(id)` | OS ou orçamento respondido |
| `origem` | `TEXT` | `NOT NULL` | `'balcao'`, `'orcamento'` ou `'novoValor'` |
| `aprovado` | `INTEGER` | `NOT NULL` | 1 = aprovou, 0 = recusou |
| `servico` | `TEXT` | `NOT NULL` | Serviço apresentado ao cliente |
| `valor_centavos` | `INTEGER` | `NULLABLE` | Valor apresentado, em centavos |
| `data_resposta` | `INTEGER` | `NOT NULL` | Data/Hora em Unix Epoch (segundos) |

#### 5. Tabela `pagamentos`
Dinheiro recebido. É a fonte do faturamento.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador do pagamento |
| `ordem_id` | `INTEGER` | `FOREIGN KEY -> ordens_servico(id)` | OS que foi paga |
| `valor_centavos` | `INTEGER` | `NOT NULL` | Valor recebido, em centavos |
| `forma` | `TEXT` | `NOT NULL` | `'pix'`, `'dinheiro'`, `'debito'` ou `'credito'` |
| `data_pagamento` | `INTEGER` | `NOT NULL` | Data/Hora em Unix Epoch (segundos) |

---

### 📐 Diagrama Entidade-Relacionamento (ERD)

```mermaid
erDiagram
    CLIENTES ||--o{ APARELHOS : "1 : N (possui)"
    APARELHOS ||--|{ ORDENS_SERVICO : "1 : N (consertos)"
    ORDENS_SERVICO ||--o{ APROVACOES : "1 : N (respostas)"
    ORDENS_SERVICO ||--o{ PAGAMENTOS : "1 : N (recebidos)"
    CLIENTES {
        int id PK "Auto Increment"
        string nome "NotNull"
        string telefone "NotNull"
        string cpf UK "Só números"
    }
    APARELHOS {
        int id PK "Auto Increment"
        int cliente_id FK "Ref: clientes(id)"
        string modelo "Ex: iPhone 13"
        string cor "NotNull"
        string armazenamento "Ex: 128GB"
        string imei "15 números, opcional"
    }
    ORDENS_SERVICO {
        int id PK "Auto Increment"
        int aparelho_id FK "Ref: aparelhos(id)"
        string tipo_registro "OS | Orçamento"
        int data_entrada "Unix Epoch (segundos)"
        string senha_desbloqueio "Acesso a testes"
        int check_display "0 = Falso | 1 = Verdadeiro"
        int check_touch "0 = Falso | 1 = Verdadeiro"
        int deixou_chip "0 = Falso | 1 = Verdadeiro"
        int deixou_pelicula "0 = Falso | 1 = Verdadeiro"
        int deixou_capinha "0 = Falso | 1 = Verdadeiro"
        string problema_relatado "Sintomas"
        string servico_executado "Procedimento"
        int valor_centavos "Centavos"
        string status "Pendente | Em Manutenção | Aguardando Retirada | Concluído"
    }
    APROVACOES {
        int id PK "Auto Increment"
        int ordem_id FK "Ref: ordens_servico(id)"
        string origem "balcao | orcamento | novoValor"
        int aprovado "0 = Recusou | 1 = Aprovou"
        string servico "Apresentado ao cliente"
        int valor_centavos "Centavos"
        int data_resposta "Unix Epoch (segundos)"
    }
    PAGAMENTOS {
        int id PK "Auto Increment"
        int ordem_id FK "Ref: ordens_servico(id)"
        int valor_centavos "Centavos"
        string forma "pix | dinheiro | debito | credito"
        int data_pagamento "Unix Epoch (segundos)"
    }
```

---

### ⚡ Queries & Agregadores Notáveis

- **Regras da Loja:** aprovar, recusar, receber e entregar são operações do `AppDatabase`. Cada uma relê a OS e grava na mesma transação, então uma tela desatualizada não desfaz o que outra gravou.
- **Entrada do Aparelho:** `inserirOrdem()` grava a OS e a ficha nova na mesma transação: ou entram as duas, ou nenhuma.
- **Junções de Tabelas (Inner Join):** `listarOrdensComCliente()` junta `ordens_servico`, `aparelhos` e `clientes` na classe auxiliar `OrdemComCliente`. Com `clienteId`, traz só as OS de um cliente.
- **Agrupamento de BI (Curva ABC):** `obterVolumePorModelo()` conta as OS por `aparelhos.modelo`, da maior demanda para a menor. Cor e armazenamento não separam o modelo.
- **Segurança de Leitura (`SQLGuard`):** O módulo de IA executa queries arbitrárias geradas por SLM/Cloud via `customSelect()`, com validação rigorosa de comandos estritamente de leitura.

---

## 🚀 Como Executar o Projeto

### Pré-requisitos
* [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado na versão 3.32, a partir da `3.32.1` (que traz o Dart 3.8.1). Com a `3.50.4` o projeto instala e passa nos testes, mas não gera o app Android: ela exige Gradle 9.3.1, e o projeto usa o 8.12
* Dispositivo físico Android/iOS ou Emulador (Android Studio / Xcode)
* Git instalado

### Passo a Passo

1. **Clonar o Repositório:**
   ```bash
   git clone https://github.com/AnthyGuedes/Telecell-Mobile.git
   cd Telecell-Mobile
   ```

2. **Instalar as Dependências:**
   ```bash
   flutter pub get
   ```

3. **Gerar os arquivos do Drift ORM (Opcional se alterado o esquema):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Executar a Aplicação:**
   ```bash
   flutter run
   ```

---

## 💎 Diferenciais e Boas Práticas Aplicadas

- **Offline-First:** Dados 100% salvos localmente via SQLite com baixíssima latência.
- **IA Privada e Segura:** Agente Analista com validação `SQLGuard` executando em modo leitura.
- **UX Adaptativa:** Formulários de fácil preenchimento com teclado otimizado para ambiente de oficina/balcão.
- **Data-Driven Inventory Management:** Decisão de compra baseada em evidência empírica das ordens de serviço executadas.
- **Design System Coeso:** Paleta de cores moderna com Material 3, cantos arredondados e navegação fluida.

---

<p align="center">
  Desenvolvido por <b>Anthy Guedes</b> 🚀
</p>
