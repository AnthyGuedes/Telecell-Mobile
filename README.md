# 📱 Telecell Mobile — Gestor de Ordens de Serviço & Inteligência de Estoque

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Drift](https://img.shields.io/badge/Drift_ORM-2.14-blue?style=for-the-badge)
![Version](https://img.shields.io/badge/Vers%C3%A3o-1.1.0%2B2-brightgreen?style=for-the-badge)

O **Telecell Mobile** é um sistema em **Flutter** para gestão de assistência técnica de smartphones, tablets e eletrônicos. Ele roda em um PC da loja, e os outros aparelhos abrem pelo navegador, no Wi-Fi da loja. O sistema une a operacionalização diária de ordens de serviço (OS) e orçamentos (OC), um módulo de **Inteligência de Estoque (Matriz Curva ABC)** e um **Agente Analista de Dados 100% Local (Text-to-SQL)** (em pausa) para tomada de decisão ágil e segura sem necessidade de internet.

---

## 🎯 Principais Funcionalidades

### 1. 📊 Dashboard Estratégico (Visão Geral)
* **Métricas em Tempo Real:** Indicadores visuais do volume total de serviços, divididos por status (*Pendentes*, *Em Manutenção*, *Aguardando Retirada* e *Concluídos*).
* **Busca Inteligente Unificada:** Campo de busca em tempo real com filtro instantâneo por **Nome do Cliente**, **CPF**, **Modelo do Aparelho** ou **ID da OS**.
* **Navegação por Filtros:** Toque em qualquer card de métrica para filtrar a lista diretamente pela etapa selecionada.
* **Ações Rápidas (Quick Actions):** Atalhos diretos para criação de nova OS, novo Orçamento, consulta de clientes e análise de estoque.

* **No Computador:** Menu fixo à esquerda, os cinco cards em uma linha, as últimas ordens no painel e a lista ao lado da OS aberta. Celular e tablet têm o visual de toque.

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
> ⏸️ **Em pausa:** saiu do menu até a etapa 6 do plano. O código continua no projeto, e o restante do sistema funciona normalmente.

* **Consultas em Linguagem Natural:** Converte perguntas em português (ex: *"Qual foi o meu faturamento no mês?"*) em SQL estritamente em modo de leitura.
* **Execução Offline Segura:** Funciona diretamente no dispositivo com modelo SLM local ou fallback Gemini Cloud.
* **Camada de Proteção `SQLGuard`:** Validação em 6 camadas que impede instruções de escrita (`INSERT`, `UPDATE`, `DELETE`, `DROP`).
* **Documentação Técnica:** Para detalhes completos do módulo, consulte [`DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md`](DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md).

### 6. 🔐 Equipe e Segurança
* **Um login por pessoa**, aberto em um aparelho por vez. Todos fazem tudo; só o dono cria perfis e cuida da cópia de segurança.
* **Uma pessoa por OS:** enquanto alguém mexe em uma OS, os outros aparelhos só veem, com o nome de quem está nela.
* **Quem fez o quê:** cada OS mostra o registro das ações. O que foi apagado aparece só para o dono.
* **Senha do aparelho escondida** até alguém tocar, e o sistema anota quem viu.
* **Cópia de segurança criptografada**, todo dia na pasta da nuvem e toda semana em um HD externo.

---

## 🏪 Instalar na loja

O servidor é um programa que fica aberto em um PC com Windows. Os outros aparelhos não instalam nada.

> ⚠️ **Antes de cadastrar clientes reais:** a conexão dentro da loja ainda não é criptografada. Quem estiver no mesmo Wi-Fi pode conseguir ler CPF e senhas. Separe o Wi-Fi dos clientes do Wi-Fi da equipe.

### Primeira vez, no PC

1. **Baixe o programa:** no GitHub, abra **Actions → Windows**, a execução mais recente com ✅, e baixe **Telecell-Windows**. É preciso estar conectado ao GitHub, e o arquivo expira em 90 dias.
2. **Extraia** em uma pasta fixa, como `C:\Telecell`. O banco fica em `C:\Telecell\dados`: não ponha essa pasta dentro do OneDrive nem do Google Drive.
3. **Abra o `telecell.exe`.** O Windows pode avisar que não conhece o programa, porque ele não tem assinatura paga: **Mais informações → Executar assim mesmo**. Quando o firewall perguntar, permita só em **redes privadas**.
4. **Crie o perfil do dono:** neste PC, abra `http://localhost:8080`. Só ali dá para criar.
5. **Ligue a cópia de segurança:** no menu, **Equipe e Cópia → Pastas e Senha**. Escreva a senha da cópia em um papel e guarde longe do PC: sem ela, ninguém abre a cópia.

### Nos outros aparelhos

Abra no navegador o endereço que aparece na janela do programa, como `http://192.168.0.10:8080`, e entre com o seu perfil.

### Para o endereço e o servidor não sumirem

- **Endereço fixo:** no roteador, reserve o IP do PC. Sem isso, o endereço pode mudar.
- **Abrir com o Windows:** aperte `Win + R`, digite `shell:startup` e ponha ali um atalho do `telecell.exe`.
- **Não dormir:** nas opções de energia do Windows, desligue a suspensão automática.

### Se algo der errado

| Situação | O que fazer |
|---|---|
| O dono esqueceu a senha | feche o programa e rode `telecell nova-senha` na pasta dele |
| Alguém da equipe esqueceu a senha | o dono dá uma senha nova na tela da equipe |
| Aparelho perdido ou quebrado com o perfil aberto | o dono encerra o acesso na tela da equipe; o do próprio dono se encerra entrando pelo PC |
| O PC quebrou | em outro PC, instale o programa e rode `telecell restaurar <arquivo>` com a cópia mais nova (`.tcbk`) |
| O servidor ou o Wi-Fi caiu | anote no papel e lance depois |

### Atualizar

Feche o programa, troque o `telecell.exe` e a pasta `site` pelos novos e abra de novo. A pasta `dados` fica como está.

---

## 🛠️ Arquitetura & Tecnologias

```
navegador (telas em Flutter) ──► telecell.exe (servidor em Dart) ──► dados/telecell.db (SQLite)
                                                                 └─► cópias cifradas: nuvem e HD
```

- **Só o servidor abre o banco.** As telas pedem uma ação com nome (`POST /api/<operação>`), e ele confere o perfil, a trava da OS e as regras da loja antes de gravar.
- **Trava da OS:** abrir uma OS devolve um código, e toda mudança precisa dele. Sem sinal por 1 minuto, o código vence. Quem voltar com o código velho não grava, então não apaga o que outra pessoa fez.
- **Senhas de login:** só o resumo (Argon2id) fica no banco. 5 erros seguidos bloqueiam por 1 minuto.
- **Cópias:** AES-256-GCM. A senha não fica guardada; a chave que sai dela fica em `dados/copias.json`. Ficam as 30 cópias mais novas em cada lugar.

| Camada / Componente | Tecnologia Utilizada | Descrição |
| :--- | :--- | :--- |
| **Framework UI** | Flutter 3.32+ (Material Design 3) | Componentes visuais estilizados e responsivos. |
| **Linguagem** | Dart | Orientação a objetos e tipagem forte. |
| **Banco de Dados** | Drift (SQLite Native) | ORM persistente para relacional com suporte a joins complexos e queries tipadas. |
| **Agente Inteligente** | Módulo AI Local (em pausa) | Conversão Text-to-SQL com trava de leitura e relatórios Markdown. |
| **Servidor** | `shelf` | Atende as telas e a API dentro da loja. |
| **Segurança** | `cryptography` | Resumo das senhas e cópias cifradas. |
| **Gráficos & BI** | `fl_chart` | Gráficos de barras interativos para análise da curva ABC. |
| **Gerenciamento de Estado** | StatefulWidgets | O painel e as listas se atualizam a cada 15 segundos. |

---

## 📂 Estrutura de Diretórios

```
Telecell-Mobile/
├── DOCS_WALKTHROUGH_AGENTE_ANALISTA_LOCAL.md # Guia técnico do Agente Analista de Dados
├── .github/workflows/       # Testa no Windows e monta o programa da loja
├── bin/servidor.dart        # O programa que fica ligado no PC
├── assets/fontes/           # Roboto, para a página abrir sem internet
├── android/                 # Projeto nativo Android (sem uso desde a etapa 4)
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
│   │   ├── app_database.dart   # Tabelas (Clientes, Aparelhos, OrdensServico, Aprovacoes, Pagamentos, Perfis, Acessos, Registros) e Queries
│   │   └── app_database.g.dart # Código gerado automaticamente pelo Drift
│   ├── dados/loja.dart      # Como as telas falam com o servidor
│   ├── servidor/            # Operações, login, trava da OS e cópia de segurança
│   ├── regras/              # Regras da loja: dinheiro, aprovação, pagamento, entrega e identificação
│   ├── screens/             # Módulos de Interface com o Usuário (UI)
│   │   ├── entrar_page.dart               # Entrada e primeiro perfil
│   │   ├── perfis_page.dart               # Do dono: equipe, cópia e o que foi apagado
│   │   ├── enderecos.dart                 # O endereço de cada tela
│   │   ├── moldura.dart                   # Menu do computador e aviso de texto não salvo
│   │   ├── linha_da_ordem.dart            # Uma OS em duas linhas, no computador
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

O banco de dados relacional foi construído com **Drift ORM** sobre a engine **SQLite** nativa. Só o servidor abre o arquivo, `dados/telecell.db`.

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

#### 6. Tabela `perfis`
Quem pode entrar. Perfil não é apagado, só desativado, para o registro continuar com o nome.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador do perfil |
| `nome` | `TEXT` | `NOT NULL` | Nome, como aparece para a equipe |
| `chave` | `TEXT` | `NOT NULL UNIQUE` | O nome sem diferença de maiúscula e espaço |
| `dono` | `INTEGER` | `DEFAULT 0` | 1 = o dono |
| `ativo` | `INTEGER` | `DEFAULT 1` | 0 = não entra mais |
| `senha_resumo` | `TEXT` | `NOT NULL` | Resumo da senha, que não volta a ser a senha |

#### 7. Tabela `acessos`
Onde cada perfil está aberto. A chave é o perfil, então ele não abre em dois aparelhos.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `perfil_id` | `INTEGER` | `PRIMARY KEY`, `FOREIGN KEY -> perfis(id)` | Quem entrou |
| `bilhete_resumo` | `TEXT` | `NOT NULL UNIQUE` | Resumo do bilhete guardado no navegador |
| `aparelho` | `TEXT` | `NOT NULL` | Ex: *"Celular Android (Chrome)"* |
| `desde` | `INTEGER` | `NOT NULL` | Data/Hora em Unix Epoch (segundos) |

#### 8. Tabela `registros`
Quem fez cada coisa. Só recebe linhas novas.

| Coluna (SQL) | Tipo (SQLite) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Identificador do registro |
| `ordem_id` | `INTEGER` | `NULLABLE` | OS, sem chave estrangeira: o registro continua depois que ela é apagada |
| `perfil_id` | `INTEGER` | `FOREIGN KEY -> perfis(id)` | Quem fez |
| `acao` | `TEXT` | `NOT NULL` | O que foi feito, em texto |
| `so_dono` | `INTEGER` | `DEFAULT 0` | 1 = aparece só para o dono |
| `quando` | `INTEGER` | `NOT NULL` | Data/Hora em Unix Epoch (segundos) |

---

### 📐 Diagrama Entidade-Relacionamento (ERD)

```mermaid
erDiagram
    CLIENTES ||--o{ APARELHOS : "1 : N (possui)"
    APARELHOS ||--|{ ORDENS_SERVICO : "1 : N (consertos)"
    ORDENS_SERVICO ||--o{ APROVACOES : "1 : N (respostas)"
    ORDENS_SERVICO ||--o{ PAGAMENTOS : "1 : N (recebidos)"
    PERFIS ||--o| ACESSOS : "1 : 0 ou 1 (aberto em)"
    PERFIS ||--o{ REGISTROS : "1 : N (fez)"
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

## 🚀 Como Executar o Projeto (desenvolvimento)

### Pré-requisitos
* [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado na versão 3.32, a partir da `3.32.1` (que traz o Dart 3.8.1). Com a `3.50.4` o projeto instala e passa nos testes, mas não gera o app Android: ela exige Gradle 9.3.1, e o projeto usa o 8.12
* Um navegador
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

4. **Montar as telas e ligar o servidor:**
   ```bash
   flutter build web --no-web-resources-cdn
   ```
   ```bash
   dart run bin/servidor.dart
   ```
   Abra `http://localhost:8080`. O banco de desenvolvimento fica em `build/dados`, que o Git ignora.

---

## 💎 Diferenciais e Boas Práticas Aplicadas

- **Sem depender da internet:** os dados ficam no PC da loja, e o sistema funciona sem conexão externa.
- **IA Privada e Segura:** Agente Analista com validação `SQLGuard` executando em modo leitura.
- **UX Adaptativa:** Formulários de fácil preenchimento com teclado otimizado para ambiente de oficina/balcão.
- **Data-Driven Inventory Management:** Decisão de compra baseada em evidência empírica das ordens de serviço executadas.
- **Design System Coeso:** Paleta de cores moderna com Material 3, cantos arredondados e navegação fluida.

---

<p align="center">
  Desenvolvido por <b>Anthy Guedes</b> 🚀
</p>
