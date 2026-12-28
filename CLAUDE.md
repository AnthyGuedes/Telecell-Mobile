# CLAUDE.md — Telecell Mobile

Sistema de ordens de serviço (OS) e orçamentos para uma loja de assistência técnica de celulares, feito em Flutter. Neste arquivo, "eu" é o dono do projeto e "você" é o Claude.

## 1. Onde estamos

**Rumo:** sair de um app que vive em um aparelho só para um servidor local na loja, aberto pelo navegador em tablets, celulares e notebook.

| Etapa | Pronta quando | Estado |
|---|---|---|
| 1. Fazer instalar do zero, com a IA no aparelho em pausa | uma cópia limpa instala, passa nos testes e gera o app | 🟡 em revisão |
| 2. Corrigir as regras que erram dinheiro e tipo de atendimento | cada regra tem um teste | 🟡 em revisão |
| 3. Banco novo | as telas atuais funcionam com as tabelas novas | 🟡 em revisão |
| 4. Servidor local, login e backup | dois aparelhos não se sobrescrevem | 🟡 em revisão |
| 5. Telas para tablet e notebook | o painel cabe na tela, e atualizar a página não perde a OS | 🟡 em revisão |
| 6. Estoque e IA | a definir | ⬜ |

**Decisões tomadas**

| Data | Decisão | Motivo |
|---|---|---|
| 27/12/2026 | Acesso pelo navegador, não por app instalado | Nada para instalar em cada aparelho |
| 27/12/2026 | Servidor em um PC com Windows da loja | Já fica ligado; sem compra nova |
| 27/12/2026 | Se o servidor ou o Wi-Fi cair, anotar no papel e lançar depois | Caminho mais simples para começar |
| 27/12/2026 | O banco pode ser redesenhado sem migração | O app é protótipo, sem dados reais |
| 27/12/2026 | Orçamento aprovado vira OS, com o mesmo número | Um registro só, do orçamento à entrega |
| 27/12/2026 | Uma OS pode ter vários pagamentos, cada um com valor, forma e data | Cobre sinal, parcelas e formas diferentes |
| 27/12/2026 | O aparelho só sai da loja quitado | Nada sai fiado |
| 27/12/2026 | Valor acima do aprovado exige nova aprovação do cliente; desconto passa direto | Orçamento aprovado só muda por acordo ([CDC, art. 40, § 2º](https://www.tjdft.jus.br/institucional/imprensa/campanhas-e-produtos/direito-facil/edicao-semanal/pratica-abusiva-servico-sem-orcamento)) |
| 27/12/2026 | Orçamento recusado não é cobrado, e o valor orçado fica guardado | Regra geral do órgão de defesa do consumidor ([Decon/MPCE](https://mpce.mp.br/decon/duvidas/servicos/cobranca-por-orcamento-e-legal/)) |
| 27/12/2026 | Faturamento é o dinheiro recebido, na data de cada pagamento | Bate com o caixa |
| 27/12/2026 | Etapas 2 e 3 separadas; as tabelas de aprovações e pagamentos já nascem no formato final | As regras ficam certas antes, sem trabalho repetido |
| 27/12/2026 | Orçamento só sai de "Pendente" aprovado ou recusado | Os botões de status pulavam a aprovação |
| 27/12/2026 | Formas de pagamento: Pix, dinheiro, débito e crédito. Cartão conta no dia da compra, pelo valor cheio | Lançamento simples, sem descontar a taxa da maquininha |
| 27/12/2026 | OS aberta direto no balcão nasce com o valor combinado como aprovado | O cliente já combinou na hora |
| 27/12/2026 | Pagamento errado ou devolvido pode ser excluído antes da entrega; OS com pagamento não pode ser apagada | Corrige engano sem sumir com dinheiro do faturamento |
| 27/12/2026 | A aprovação não volta atrás: a tela pergunta "O cliente aprovou?" antes, e a OS não retorna para "Pendente". O orçamento recusado pode ser reaberto | O que foi combinado com o cliente fica registrado |
| 27/12/2026 | Pagamento só entra depois da aprovação, e nunca acima do que falta | Só se recebe o que foi combinado |
| 27/12/2026 | A aprovação fica na tabela de aprovações; o texto "Orçamento Aprovado:" não entra mais no campo do serviço | Cada aprovação guarda valor e data, e o campo guarda só o serviço |
| 27/12/2026 | Tocar no status "Aguardando Retirada" faz o mesmo que "Concluir Reparo" | O que foi digitado não se perde |
| 27/12/2026 | Ticket médio é o dinheiro recebido dividido pelas OS que tiveram pagamento no período | Acompanha a regra do faturamento |
| 27/12/2026 | Cada aparelho tem uma ficha com modelo, cor, memória e IMEI opcional, e a OS aponta para ela | Junta todos os consertos do mesmo aparelho |
| 27/12/2026 | O orçamento continua com um valor só, sem separar peça e mão de obra | É o mais rápido no balcão |
| 27/12/2026 | CPF e senha do aparelho continuam obrigatórios e guardados, como hoje | A senha é necessária para mexer no aparelho |
| 27/12/2026 | CPF repetido abre o cadastro que já existe | Um cadastro por CPF, com o histórico junto |
| 27/12/2026 | O modelo é digitado com sugestão dos já usados; maiúscula e espaço não criam outro modelo | A Curva ABC para de dividir o mesmo modelo |
| 27/12/2026 | Garantia e prazo de entrega ficam para depois do banco novo | A etapa fica menor, e acrescentar depois é simples |
| 27/12/2026 | O app abre vazio, em um arquivo de banco novo; o antigo fica no aparelho, sem ser lido nem apagado | O app é protótipo, sem dados reais |
| 27/12/2026 | Cliente que volta: escolhe o aparelho na lista ou toca em "Outro aparelho" | Substitui o "Puxar Dados", que só via a última OS |
| 27/12/2026 | Modelo e cor de aparelho já cadastrado não mudam no cadastro da OS; só dá para completar o IMEI | A mesma ficha vale para todos os consertos |
| 27/12/2026 | A senha fica guardada em cada OS também depois da entrega | Como já era |
| 27/12/2026 | IMEI, se preenchido, tem 15 números, e pode se repetir em outro cliente | O aparelho pode ter sido vendido |
| 27/12/2026 | A Curva ABC conta por modelo, juntando cores e memórias | Cor e memória dividiam o mesmo modelo |
| 27/12/2026 | Apagar a única OS de um aparelho apaga também a ficha dele | Não sobra ficha sem conserto |
| 27/12/2026 | CPF repetido: antes de abrir o cadastro que já existe, a tela mostra de quem ele é e pergunta | Um número errado cairia no cadastro de outra pessoa |
| 28/12/2026 | Servidor em Dart, a linguagem do app | Aproveita as regras, o banco e os testes que já existem |
| 28/12/2026 | Um login por pessoa. Todos fazem tudo, e o sistema guarda quem fez. Só o dono cria perfis e cuida da cópia de segurança | A equipe não trava, e cada ação tem um responsável |
| 28/12/2026 | Cada perfil fica aberto em um aparelho por vez. Para usar em outro, é preciso sair no aparelho de origem | Ninguém usa o perfil de outra pessoa em paralelo |
| 28/12/2026 | O acesso não termina sozinho: só a própria pessoa sai, ou o dono encerra, pelo perfil dele ou no PC do servidor | Quase nunca digitar a senha; o dono resolve aparelho quebrado ou perdido |
| 28/12/2026 | Enquanto uma pessoa mexe em uma OS, ela fica travada para as outras | Só uma pessoa muda a OS por vez |
| 28/12/2026 | O registro de quem fez aparece para todos dentro da OS; o que foi apagado, só para o dono | A equipe sabe com quem falar sobre cada conserto |
| 28/12/2026 | A senha do aparelho fica escondida até alguém tocar, e o sistema guarda quem viu | Quem passa pelo balcão não lê |
| 28/12/2026 | Cópia de segurança criptografada: todo dia na nuvem e toda semana em um HD externo guardado fora do PC | Se um vírus atingir o PC e a nuvem, o HD se salva |
| 28/12/2026 | A trava da OS solta quando a pessoa fecha a tela, fica 1 minuto sem conexão ou o dono libera | Aparelho que dormiu não prende a OS nem grava por cima |
| 28/12/2026 | O primeiro perfil, o do dono, só pode ser criado no PC do servidor | Ninguém no Wi-Fi vira dono |
| 28/12/2026 | Senha de login com 8 caracteres ou mais; 5 erros seguidos bloqueiam por 1 minuto | Dificulta adivinhar |
| 28/12/2026 | O app Android deixa de ser usado, e a pasta fica. O Analista de IA sai do menu até a etapa 6 | Um jeito só de usar, pelo navegador |
| 28/12/2026 | Separar o Wi-Fi dos clientes e criptografar a conexão ficam para depois | O dono verifica no futuro |
| 28/12/2026 | O cadastro do cliente não trava: se mudou em outro aparelho, a segunda pessoa é avisada antes de gravar | Mudar um cadastro é rápido, e o aviso basta |
| 28/12/2026 | Pagamento apagado também aparece só para o dono, e não dentro da OS | Segue a regra do que foi apagado |
| 28/12/2026 | IMEI diferente do que a ficha já tem é recusado com aviso | Antes era ignorado, sem ninguém saber |
| 28/12/2026 | O painel e as listas se atualizam sozinhos a cada 15 segundos | Mostram o que mudou nos outros aparelhos |
| 28/12/2026 | Cópia diária depois das 18h; ficam as 30 mais novas em cada lugar; a senha da cópia tem 12 caracteres ou mais | Pega o dia de trabalho sem encher o disco, e a senha protege o arquivo fora da loja |
| 28/12/2026 | As pastas e a senha da cópia só mudam no PC do servidor | De longe, daria para desviar as cópias |
| 28/12/2026 | A fonte Roboto fica dentro do projeto | A página abre sem internet |
| 28/12/2026 | No computador, menu fixo à esquerda | Tudo a um clique, de qualquer tela |
| 28/12/2026 | No computador, a lista de OS e a OS aberta ficam lado a lado; a OS clicada fica travada para os outros | Vê a OS sem sair da lista |
| 28/12/2026 | Celular e tablet ficam com o visual de antes, inclusive o tablet deitado | Quem já usa não precisa reaprender |
| 28/12/2026 | Conta como computador: Windows, Mac ou Linux, com mouse e janela larga (1000 px ou mais). Janela estreita usa o visual do celular | Um tablet pode se apresentar como computador, mas não tem mouse |
| 28/12/2026 | No computador, trocar de OS solta a anterior; se há algo digitado e não salvo, a tela pergunta antes | Nada se perde sem querer |

## 2. Modo TDAH

- **Um objetivo por vez.** Não comece outra etapa sem eu pedir.
- **Tarefas curtas:** no máximo 5 passos por plano. Se um passo passar de uns 45 minutos, divida em partes de uns 10.
- **Respostas fáceis de ler:** conclusão primeiro, blocos curtos, sem textão. Termo técnico novo vem explicado em 1 linha.
- **Progresso visível:** `[■■□□□] passo 2/5`.
- **Fim da resposta:** uma linha com `Próximo passo:`.
- **Se eu travar ou me dispersar:** resuma em 3 linhas o que já funciona, o que falta e o erro atual. Depois ofereça: dividir em passos menores, explicar de outro jeito, você fazer e eu revisar, ou deixar para depois.
- **Ideia fora da etapa:** anote em 1 linha na seção 8 e volte ao que estávamos fazendo.

## 3. Papéis e dúvidas

- **Eu decido; você mapeia, pergunta e recomenda.** Decisão tomada sem mim é desvio: avise e registre como desvio.
- **Perguntar é melhor do que supor.** Antes de planejar ou programar, tire toda dúvida sobre:
  - regra da loja: orçamento, pagamento, garantia, prazos e quem decide cada coisa;
  - uso: quem usa (atendente, técnico, dono), em qual aparelho e o que acontece quando algo dá errado;
  - arquitetura e banco: onde cada dado fica e quem confere;
  - conexões: rede da loja, navegador, WhatsApp e impressão;
  - segurança e privacidade: CPF, telefone e senha do aparelho;
  - qualquer ponto difícil de desfazer.
- **Como perguntar:** até 3 perguntas por vez, da mais importante para a menos importante, com 2 a 4 opções. A recomendada vem primeiro, e cada opção diz em 1 linha o que se ganha e o que se perde. Dúvida que não trava a etapa vai para a seção 8.
- **Tema amplo:** antes das opções, mapeie o que existe, o que falta, as dependências e os riscos.
- **Toda decisão traz:** o contexto, as opções com impacto em código, testes, custo e segurança, sua recomendação com o motivo e o que fica em aberto.
- **Registro:** minha escolha entra na tabela da seção 1, com data e motivo. Regra da loja sem registro não existe: pergunte.

## 4. Fluxo de uma etapa

1. **Objetivo** em 1 linha e o "pronta quando".
2. **Dúvidas** da seção 3.
3. **Plano** com até 5 passos, os arquivos que vão mudar e o risco. Espere o meu "ok".
4. **Implementação** só nos arquivos do plano. Precisou de outro: pare e explique o motivo.
5. **Conferência:** os comandos da seção 7 e, se mudou tela, abrir o app e olhar.
6. **Entrega:** commit, pull request em rascunho e explicação simples de cada mudança.
7. **Fechamento:** atualize a tabela da seção 1 e pare. Quem aprova e faz o merge sou eu.

Subagentes e resumo do dia (`docs/resumos/RESUMO_AAAA-MM-DD.md`): só quando eu pedir.

## 5. Divisão em partes

Quando a etapa mistura mudanças independentes, divida em partes (A, B, C...) e mostre antes uma tabela com o que cada uma faz e o risco.

- Cada parte tem um objetivo só e uma lista fechada de arquivos.
- Ordem: primeiro o que não muda o comportamento atual, depois a integração, por último a documentação.
- Cada parte termina com os testes rodados, dizendo quantos passavam antes e quantos passam depois.
- Um commit por parte. A mensagem explica o que mudou e por quê, sem depender da conversa.

Motivo: se algo quebrar, fica fácil saber em qual parte foi, e cada revisão fica pequena.

## 6. Rigor

- Nunca invente regra, dado, resultado, medição, API ou referência. Sem fonte, diga que não sabe e proponha como verificar.
- Separe o que foi testado, o que veio de uma fonte (link, ou arquivo e linha) e o que é suposição.
- Errou: corrija e avise, sem esconder.
- Mudança cirúrgica: não reformate nem refatore o que está fora do plano.
- Não instale programa, adicione dependência, apague arquivo nem troque tecnologia sem o meu "ok".
- Este repositório é público. Use só dados fictícios em testes, exemplos e imagens. Nunca versione banco `.db`, chave, senha ou dado de cliente.

## 7. Comandos

Flutter 3.32, a partir da 3.32.1 (que traz o Dart 3.8.1). A 3.50.4 instala e testa, mas não gera o app Android: ela exige Gradle 9.3.1, e o projeto usa o 8.12.

| Para | Comando |
|---|---|
| Instalar | `flutter pub get` |
| Analisar | `flutter analyze` |
| Testar | `flutter test` |
| Montar as telas | `flutter build web --no-web-resources-cdn` |
| Ligar o servidor, depois de montar as telas | `dart run bin/servidor.dart` |
| Gerar o código do banco, depois de mudar tabelas | `dart run build_runner build --delete-conflicting-outputs` |

## 8. Para depois

Ideias e dúvidas que não travam a etapa atual, uma por linha.

- Wi-Fi: clientes e equipe usam a mesma rede, e sem criptografia alguém nela pode ler CPF e senhas. Resolver antes de cadastrar clientes reais.
- IA: fica em pausa até as regras estarem certas, ou volta antes? No navegador, a IA no aparelho exige HTTPS (conexão com certificado).
- Flutter: ficar no 3.32 ou subir para a versão atual, o que pede atualizar pelo menos o Gradle?
- Enviar ou imprimir o orçamento: o art. 40 do CDC pede peça e mão de obra, condições de pagamento e datas. Com um valor só, escrever isso no campo do serviço?
- Painel: mostrar quanto entrou no mês?
- Devolução de parte do dinheiro: hoje é excluir o pagamento e lançar o valor certo, que fica com a data de hoje.
- Lançar depois o que foi anotado no papel: a OS e o pagamento ficam com a data de hoje. Deixar informar a data certa?
- IA na nuvem: a trava de dados pessoais tem uma falha; corrigir antes de usar o Gemini.
- Modelo: se a primeira escrita sair errada, ela vale para os próximos, e nenhuma tela corrige. Criar a correção da ficha?
- CPF: hoje aceita qualquer número. Conferir se tem 11 números e se é válido?
- Busca: procurar também pelo IMEI?
- Aparelho que já tem uma OS aberta: avisar antes de abrir outra?
- No navegador com leitor de tela ligado, tocar na sugestão de modelo escolhe o modelo certo, mas o toque também atinge o campo que está atrás (visto na etapa 5).
- Quais etapas do conserto faltam? Ex.: aguardando peça, sem conserto, não retirado.
- Garantia: quantos dias, e o retorno abre um atendimento ligado ao antigo?
- Prazo: guardar a data prometida ao cliente?
- Estoque: só sugestão de compra, controle de peças ou também venda de acessórios?
