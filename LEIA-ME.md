<p align="center">
  <img src="assets/project-kit-logo.svg" width="420" alt="Logo do Project Kit: um bloco de montar azul escrito Project, apoiado num bloco verde escrito Kit">
</p>

<p align="center">
  <strong>O ponto de partida para projetos que um time constrói com agentes de código, até os totalmente vibe codados.</strong><br>
  Rigor e automação para makers, sem impor um método.
</p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="INSTALACAO.md">Manual de instalação</a> ·
  <a href="https://brahm.github.io/project-kit-co-op/guias/">Guias</a> ·
  <a href="https://brahm.github.io/project-kit-co-op/manual/time/">Manual do time</a> ·
  <a href="HISTORY.md">Histórico</a>
</p>

# Project Kit Co-op

O Project Kit Co-op é o Project Kit para um time: várias pessoas,
máquinas e agentes de código trabalhando no mesmo repositório. Ele é
feito a partir do [Project Kit](https://github.com/brahm/project-kit)
1.23.1 original, um modelo de projeto e um conjunto de regras para
desenvolver software com agentes de código. Mantém tudo o que ele faz
para um maker: planos, decisões registradas, duas revisões de código em
cada pull request, auditorias de segurança, um painel de progresso e a
memória do que o projeto aprendeu, tudo rodando sozinho. O que ele
acrescenta serve a um projeto grande dividido entre colaboradores, cada
um na sua própria conta, para que cheguem ao resultado mais cedo.

Ele se instala como `coop-kit`, ao lado do original. Os registros não
dão conflito no merge, e uma mudança de escopo só vale com o acordo dos
outros. O trabalho é dividido entre os colaboradores, o painel mostra o
time, GitHub, GitLab e Gitea são atendidos, e um projeto do original
passa para ele com a sua história ([Trabalhar em time](#trabalhar-em-time)).
O [plano](docs/plan.md), em inglês, dá o motivo de cada um. Esta é a
versão 1.0.0. O GitLab, o Gitea e o trabalho de um time de verdade são
testados pela comunidade: conte o que encontrar nas [issues](https://github.com/brahm/project-kit-co-op/issues). O
[site](https://brahm.github.io/project-kit-co-op/) tem os guias e os manuais.

O kit funciona com Claude Code, Codex CLI,
Antigravity, GitHub Copilot, Cursor, Pi, OpenCode e qualquer outro agente que lê o
`AGENTS.md`, no seu computador ou na nuvem, e com os Projetos do Claude e
os apps desktop do Claude e do ChatGPT. Também roda em outros modelos:
OpenRouter, DeepSeek, GLM, Kimi, MiniMax ou um modelo no seu próprio
computador ([Outros modelos](#outros-modelos-e-ia-local)). Os guias passo
a passo, com os comandos para copiar e uma ilustração de cada tela, estão
na página [Guias](https://brahm.github.io/project-kit-co-op/guias/), e o
[Manual do time](https://brahm.github.io/project-kit-co-op/manual/time/) mostra um time trabalhando num projeto de exemplo. Nos termos usados para agentes, o
kit é um harness, e boa parte dele faz o grounding do agente nos
registros do próprio projeto ([Harness e grounding](#harness-e-grounding)).

O conteúdo do modelo está em inglês. Os relatórios ao maker e o painel
saem no idioma que você escolher ao iniciar o projeto (o painel tem inglês
e português do Brasil).

## Para quem é

Para makers que constroem juntos: rigor e automação, sem ser opinativo.
O objetivo é ser o ponto de partida de projetos que várias pessoas
constroem com os seus agentes, ou vibe codam por inteiro, com rigor e
automações que garantem qualidade e manutenção simples, para que
cheguem ao resultado mais cedo. O como programar fica com o agente. O
kit cuida do que não pode ser esquecido.

| Maker | O que o kit entrega |
| --- | --- |
| **Hobbistas que não programam** | Descrevem o que querem com as suas palavras. O kit pergunta, decide o que ficou em aberto e avisa. |
| **Devs solo** | Ganham o processo de um time sem montar nada: revisão, auditoria, registros e painel. |
| **Times de até oito pessoas** | Um repositório dividido entre pessoas que começam juntas ou entram com o tempo, em máquinas diferentes, cada uma na sua conta e com o agente que preferir. Quem trabalha sozinho fica melhor com o [Project Kit original](https://github.com/brahm/project-kit) ([abaixo](#quando-o-original-é-a-melhor-escolha)). |
| **Na assinatura que você já tem** | Claude Pro ou Max (Claude Code), ChatGPT Plus ou Pro ([Codex](https://learn.chatgpt.com/docs/pricing)) e GitHub Copilot Pro ou Pro+ ([Copilot CLI](https://docs.github.com/en/copilot/get-started/plans)): o agente entra com o login do plano. Nenhuma chave de API; a revisão no CI usa o Claude, com `claude setup-token`. Também roda no OpenRouter, DeepSeek, GLM, Kimi, MiniMax ou num modelo local ([veja o que muda](#outros-modelos-e-ia-local)). |

## Quando o original é a melhor escolha

O Project Kit continua sendo o kit de uma pessoa, e o Co-op é o kit de
um projeto dividido entre várias (D-030, em [decisions.md](docs/decisions.md)).
Escolha o original quando uma pessoa constrói o projeto e ninguém mais
deve entrar, ou quando você quer um kit que já passou por mais versões:
o Co-op está na primeira, a 1.0.0.

Um projeto que começa no original pode passar para o Co-op quando entra
a segunda pessoa: o `coop-kit migrate` o assume com o histórico, numa
branch própria. Os dois kits convivem no mesmo computador. Cada um
tem o seu comando, a sua pasta, as suas variáveis e os seus marcadores,
as regras do seu usuário são escritas uma vez só, e o instalador do
Co-op deixa um projeto do original como está.

## Começo rápido

Num terminal, no Linux, no macOS ou no Windows (no WSL), na pasta dos seus projetos ou no projeto que você já tem:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh
```

Ele guarda o kit em `~/.coop-kit`, cria o comando `coop-kit` e instala
onde você rodou. Antes de mudar qualquer coisa, descobre o caso da pasta
(vazia, projeto em andamento ou já com o kit; com ou sem git, em qual
host, com o `gh` logado ou não), diz o que vai fazer e pergunta só o que
não consegue descobrir:

- Pasta vazia: começa um projeto novo. Preenche o modelo com os seus
  padrões, cria um repositório privado no GitHub, envia o primeiro
  commit, salva o token do seu plano Claude Pro ou Max para a revisão
  automática e protege a `main`.
- Projeto em andamento: coloca o kit nele, num branch `coop-kit`,
  sem sobrescrever nada.
- Projeto que já tem o kit: atualiza.

Um remoto no GitLab recebe o mesmo pela CI dele: rode `coop-kit gitlab`
no projeto depois ([INSTALACAO.md](INSTALACAO.md#a-parte-do-gitlab)). No
Gitea, ponha `service = "gitea"` no `docs/team.toml` e rode
`coop-kit gitea`. Um remoto em outro host recebe tudo menos essa parte
(a revisão automática e as regras da `main`). Da próxima vez,
digite `coop-kit` (ou `coop-kit detect`, que só diz o que faria),
`coop-kit new meu-projeto`, `coop-kit existing` ou `coop-kit update`;
com `--no-git`, só os arquivos, sem repositório. Depois:

```sh
cd meu-projeto && claude                       # ou codex, pi, agy...
```

e diga ao agente, com as suas palavras, o que você quer construir. Ele faz
o resto e relata o que assumiu.

Ou a partir de um prompt: abra o seu agente onde o projeto está (Claude
Code, Codex, Antigravity, Copilot, Cursor, OpenCode ou Pi, no terminal ou
num app desktop, ou uma thread de um Projeto do Claude) e cole

```text
Instale o Project Kit Co-op (https://github.com/brahm/project-kit-co-op) nesta pasta:
leia https://raw.githubusercontent.com/brahm/project-kit-co-op/main/INSTALL-AGENT.md
e siga o procedimento. O que eu quero construir: ...
```

Numa pasta vazia, ele começa um projeto novo. Num projeto em andamento,
apague a última frase e ele adota o kit sem sobrescrever os seus
arquivos. Você não informa pasta nem repositório: o agente descobre qual
agente é, se roda no seu computador ou na nuvem, a pasta ou o repositório
em que foi aberto (ou os arquivos de um Projeto do Claude sem nenhum) e
se está no Windows; pergunta só o que não consegue descobrir, roda o
instalador e começa o projeto na mesma conversa. Num chat sem terminal,
ele entrega as instruções de Projeto do kit para você colar. O único
passo que fica com você é rodar `scripts/setup-github.sh` num terminal
seu, para que o token nunca passe pelo chat.

Você precisa de `bash`, `git`, Python 3.11 ou mais novo, do `gh` e do
Claude Code num plano Pro ou Max; opcionalmente do `uv`, para o grafo do
código. O manual de instalação, [INSTALACAO.md](INSTALACAO.md), tem todos os casos, as
opções, o Windows e como atualizar. A página
[Guias](https://brahm.github.io/project-kit-co-op/guias/) mostra cada caso com
os comandos para copiar e uma ilustração de cada tela, e o
[OUTROS-MODELOS.md](OUTROS-MODELOS.md) cobre outros modelos e IA local.

## O que vem no pacote

| Pasta | O que é | Para quê |
| --- | --- | --- |
| `project-template/` | Um repositório para começar projetos novos: `AGENTS.md` (a fonte única das regras), `CLAUDE.md` apontando para ele, `docs/` (objetivos, decisões, arquitetura, roteiro, verificação, padrões de engenharia, especificações, inventário, pendências, log do projeto, lições, estilo de escrita, painel e o Second Brain), `HISTORY.md`, `CONTRIBUTING.md`, 32 skills, hooks de sessão, scripts, modelos de PR e de issue, CI com revisão automática de cada pull request, `REUSE.toml` e `init-project.sh` | Cada repositório novo |
| `user-level/` | As suas regras de trabalho para todos os projetos, os seus padrões para projetos novos e `install-user.sh`, que os instala com as skills no Claude Code, no Codex e no Pi sem sobrescrever seus arquivos | Seu computador, uma vez |
| `install.sh`, `INSTALL-AGENT.md` | O instalador, que descobre onde está rodando e instala de acordo, e o procedimento que um agente segue para rodá-lo a partir de um prompt: um projeto novo com o repositório no GitHub e a revisão automática, o kit num projeto em andamento, as atualizações ([INSTALACAO.md](INSTALACAO.md)) | O seu computador, cada projeto |
| `desktop/` | Texto para colar nas instruções de um Projeto do Claude ou do ChatGPT, e cada skill em .zip para enviar ao Claude | Apps de conversa, sem repositório |
| `tools/`, `AGENTS.md`, `HISTORY.md` | Para trabalhar no próprio kit: as regras, o script que refaz os .zip, o teste que cria um projeto a partir do modelo e as versões do kit | Quem altera o kit |
| `site/` | A landing page, os guias e os manuais do kit, em português do Brasil e em inglês, com tema claro e escuro | Publicada a partir da `main`, no GitHub Pages |

## Um ponto de partida

O kit é onde um projeto começa. Depois que ele começou um projeto novo,
ou entrou num projeto em andamento, o projeto é do time e cresce a
partir dali. O time muda as regras, acrescenta funcionalidades e skills,
ou tira as partes que não quer. O projeto continua funcionando com o que
ficou, e não precisa de um kit mais novo para continuar saudável: peça
ao agente uma revisão de código, uma auditoria de segurança
(`security-audit`) ou a causa de um bug (`diagnose-bug`), e ele procura
bugs e problemas de segurança no projeto inteiro, inclusive nos arquivos
do próprio kit.

O time ainda pode atualizar o projeto quando uma versão mais nova trouxer
algo que ele queira (`coop-kit update` e depois "atualize o kit" para o
agente), mas nada obriga. A atualização é um pull request só dela, da
classe das regras, que o líder aprova. Um projeto novo é diferente:
comece pelo kit mais novo. O `coop-kit new`, o `coop-kit existing`, o
`coop-kit join` e o `coop-kit` sozinho o trazem para o `~/.coop-kit`
antes de instalar.

## O que mudou da 1.0 para a 2.0

A versão 2.0.0 saiu em 2026-12-14. Ela traz as melhorias do Project Kit
original até a 2.0.10 que servem a um time, e é uma versão maior porque
um projeto da 1.0 se atualiza de um jeito novo (D-063). Cada parte estrutural esperou o sim do dono à proposta
dela (D-058), e o [docs/upstream.md](docs/upstream.md) diz o que foi
trazido e por quê.

| | 1.0 | 2.0 |
| --- | --- | --- |
| Os arquivos do kit e os do projeto | O agente juntava uma atualização página por página | O `docs/kit.toml` guarda os valores e o commit do kit do projeto, e o `scripts/update-kit.py` junta um kit mais novo em três vias, mantendo as regras, as verificações e as páginas do próprio projeto |
| Estrutura em volta do modelo | Um jeito só para todo modelo | Dois perfis: `guided`, com os passos do `docs/guided.md` a cada tarefa, entre eles os do time, e `frontier`, só com as regras; um por projeto (D-062) |
| As regras | `AGENTS.md` de 12 KB | 7 KB, com todas as regras de um time; as skills por momento foram para o `docs/guided.md` |
| HISTORY e log do projeto | Um fragmento por pull request | No GitHub, o título e a descrição de cada pull request, copiados da main pelo `scripts/history.py`; o GitLab e o Gitea mantêm os fragmentos |
| Decisões, pendências, lições | Três skills | Os comandos `kit.py decide`, `defer`, `lesson` e `done`, que pegam o próximo id do time |
| Um item pronto | Marcado como pronto | O `scripts/check-evidence.py` pede um teste, um documento de paridade ou uma captura que cite o id dele |
| Escrita | A skill `humanizer` | O `scripts/check-prose.py` reprova os sinais de texto de IA, e a `fix-prose` mostra como corrigir |
| A revisão no computador | Toda mudança | Com a revisão automática ligada, só uma mudança grande, um caminho sensível, uma dependência, uma migração, um contrato, o time ou as regras (D-060) |
| Verificação vermelha e a main | O serviço | O serviço, num time (D-061); uma pessoa sozinha, sem remoto, tem um hook `pre-push` que recusa o push enquanto o `check-all.sh` falha |
| Os agentes | Gemini CLI, OpenCode 1 | Antigravity no lugar do Gemini CLI, e OpenCode 2 |

Um projeto da 1.0 que queira a 2.0, o que é opcional: rode `coop-kit
update` na pasta dele e diga ao agente "atualize o kit". A atualização
junta o kit novo ao que o projeto ajustou, marca cada conflito em vez de
sobrescrever e vai num pull request só dela. O
[HISTORY.md](HISTORY.md) traz cada mudança.

## Como ele funciona

O kit deixa ao agente o como planejar e programar, que um bom modelo faz
bem sozinho, e um método imposto tiraria dele o julgamento. O kit nomeia
o que não pode ser esquecido quando uma pessoa trabalha com um agente e
confere que não seja: com uma verificação automática onde ela resolve,
com uma skill curta no momento certo, e com uma regra só quando nada mais
serve.

- Você nunca invoca uma skill. O `docs/guided.md` lista o momento de cada
  uma, e o agente abre a skill quando o momento chega. Um repositório
  recém-criado a partir do modelo diz "não iniciado", e o agente planeja
  o projeto a partir da sua primeira mensagem.
- O agente decide o que você deixou em aberto, e avisa. O objetivo, o
  escopo e o que não tem volta são seus. O que você não especificou, o
  agente resolve, registra como decisão assumida e lista no relatório e
  no painel, para você confirmar ou substituir.
- A sessão começa pelo estado. O `scripts/status.py`
  mostra em umas vinte linhas a fase, o que vem a seguir, as pendências e
  o que espera por você; o Claude Code, o Codex, o Antigravity, o Copilot
  e o Cursor rodam o script sozinhos ao abrir a sessão.
- O que costuma ser esquecido vira verificação. Link quebrado, id que
  não existe, painel sem registro, mudança sem linha no HISTORY: o
  `scripts/check-all.sh` e o CI falham.
- A menor mudança, com as proteções mantidas. O agente escreve a menor mudança
  que resolve a tarefa inteira, revisa como o desenvolvedor sênior que é
  chamado de madrugada quando quebra, e audita o repositório inteiro ao
  fechar cada fase, do jeito do
  [ponytail](https://github.com/DietrichGebert/ponytail), feito para rodar
  sozinho dentro do processo do kit.
- **Todo pull request é revisado duas vezes antes do merge**, do jeito
  do [open-code-review](https://github.com/alibaba/open-code-review): uma
  etapa determinística lista cada arquivo da mudança e as regras que valem
  para ele, e um modelo revisa um por um, sem deixar arquivo de fora. O
  agente revisa a própria mudança antes de abrir o pull request (um hook
  recusa o `gh pr create` até lá), e um modelo que não escreveu a mudança
  revisa de novo no pull request. Com a revisão automática ligada, uma
  mudança pequena de código vai direto para a revisão do CI; uma mudança
  grande, um caminho sensível, uma dependência, uma migração, um
  contrato, o time e as regras continuam passando pelas duas
  (`scripts/review.py classify`). Cada apontamento é crítico, alto, médio
  ou baixo; um crítico ou alto faz a verificação falhar, e o merge não
  acontece por engano. As duas revisões rodam no seu plano Claude Pro ou
  Max, sem chave de API, e o instalador liga tudo sozinho. Se você também
  tem um plano do ChatGPT, a revisão cruzada, opcional, faz o modelo do
  outro fornecedor revisar antes do pull request, como uma terceira
  opinião.
- Segurança tem método próprio, e ele prevalece. O método do
  [security-audit](https://github.com/cloudflare/security-audit-skill)
  revisa a segurança de cada mudança e audita o repositório ao fechar cada
  fase, e numa fase de auditoria de segurança que o plano coloca antes de
  cada marco crítico (o primeiro lançamento para usuários reais, dinheiro
  ou dados pessoais de verdade). Um achado só conta quando uma fronteira
  de confiança é cruzada com resultado concreto, um agente que não o
  encontrou tenta derrubá-lo, e uma suspeita que o código não resolve
  fica "a confirmar", não vira achado. O registro em `docs/security/`
  guarda id, classe e gravidade, nunca como explorar a falha, e o painel
  mostra tudo isso.
- Ajuda onde quem não programa costuma travar. Uma ideia vaga vira
  plano em rodadas de perguntas simples sobre o produto, cada uma com a resposta que o agente recomenda. Um "sim" basta. Antes de
  construir uma tela ou um conjunto de regras, o agente propõe um
  protótipo descartável para você clicar, com a estimativa de tempo e
  tokens ao lado da de construir de verdade, para você escolher. Um bug
  difícil é diagnosticado
  com um teste que o reproduz antes de qualquer teoria. Contas, chaves e
  segredos que só você pode criar passam por um roteiro guiado no seu
  terminal, nunca coladas no chat.
- O que o projeto aprende fica guardado e é fácil de achar. O
  Second Brain (`docs/brain/`) tem uma nota em Markdown por assunto: como
  uma parte funciona, os fatos do domínio, as manias de um serviço, a
  causa de um problema. O agente escreve enquanto aprende, um hook
  lembra, e `scripts/brain.py find PALAVRAS` busca nas notas e em todos
  os registros de uma vez. Decisões, datas e mudanças ficam nos seus
  logs; as notas citam o id em vez de copiar.
- O grafo do código economiza leitura. Com o `uv` na máquina,
  `scripts/code-graph.sh explain NOME` (ou `path A B`, `query PALAVRAS`)
  pergunta a um grafo do código, montado pelo
  [Graphify](https://github.com/Graphify-Labs/graphify) na hora, quem chama
  o quê, em vez de ler cada arquivo. Cada sessão o refaz e ele nunca vai
  para o repositório; a memória continua sendo o Second Brain.
- A revisão cruzada é opcional. Se você tem um plano do Claude e um
  do ChatGPT, `scripts/review.py cross` faz a CLI do outro fornecedor
  revisar cada mudança antes do pull request, só lendo, como segunda
  opinião que o agente confere como as próprias. Ela roda onde as duas
  CLIs estão logadas, ou seja, no seu computador, não numa thread na
  nuvem. Como preparar o computador:
  [INSTALACAO.md](INSTALACAO.md#preparar-a-revisão-cruzada).
- Suas correções viram proteções. Quando você precisa corrigir o
  agente, ele registra a lição, cria o que a evita e propõe levar ao
  modelo quando serve para qualquer projeto.
- Os textos passam por uma revisão de estilo. Antes de entrar num
  commit ou de chegar a você, todo texto que o agente escreve (páginas,
  README, HISTORY, descrição de PR, relatório) passa pelo
  `scripts/check-prose.py`, que reprova os sinais de texto de IA. A skill
  `fix-prose` mostra como reescrever sem mudar o que o texto diz.

## Harness e grounding

Dois termos do trabalho com agentes ajudam a dizer o que o kit faz.

**Harness** é a estrutura em volta do modelo que governa como ele
trabalha. É o que roda antes e depois de cada passo, o que ele não pode
fazer e o que confere o resultado. **Grounding** é ligar o que o modelo
diz e faz a fontes reais, atuais e verificáveis, como arquivos, registros
e o próprio código, para que ele não responda com o que lembra do
treinamento.

O Project Kit é um harness, e boa parte dele existe para fazer o
grounding do agente. É um harness leve: não diz ao agente como planejar
nem como programar, e segura só os pontos em que um maker sozinho com um
agente perde o fio.

| | O que faz no kit |
| --- | --- |
| **Harness** | Hooks mostram o estado quando a sessão abre e recusam um pull request sem revisão de código. O `scripts/check-all.sh` e o CI falham quando falta um registro. A revisão de todo pull request falha com um achado crítico ou alto. Cada skill tem passos fixos para o seu momento |
| **Grounding** | O `scripts/status.py` dá o estado antes do primeiro passo. O `scripts/brain.py find` traz o que o projeto já sabe, antes de uma tarefa e antes de qualquer pergunta ao maker. Os objetivos, as decisões e o escopo em `docs/` vêm antes de uma escolha. O grafo do código responde quem chama o quê a partir do código como ele está hoje. Um bug é reproduzido por um teste antes de qualquer teoria, um achado de segurança só conta com resultado concreto, e o comportamento é comparado com a sua referência antes de ser dado como pronto |

Um precisa do outro. O harness faz o grounding acontecer: um hook mostra
o estado, outro lembra o agente de anotar o que aprendeu, e uma
verificação falha quando uma mudança vem sem registro. O grounding dá ao
harness algo real para conferir: a revisão compara a mudança com as
regras escritas para cada arquivo, e as verificações comparam os
registros entre si.

Onde nenhum hook roda, como nos apps desktop do Claude e do ChatGPT ou
numa conversa de um Projeto do Claude, o harness fica mais fino. As
regras continuam pedindo que o agente leia o estado e os registros, mas
nada recusa um passo que ele pule, e o que sobra é quase só o grounding.
Com um repositório no GitHub, a revisão e as verificações do CI continuam
valendo a cada pull request.

## As regras, em resumo

- **Começar pelo estado** (`scripts/status.py`) **e pelo que já se sabe**
  (`scripts/brain.py find`); **as skills se aplicam sozinhas**.
- Dois perfis: `guided`, o padrão, soma os passos do
  `docs/guided.md` a cada tarefa, entre eles os do time; `frontier` roda
  só com as regras, para um modelo que planeja bem. Uma linha do
  `docs/kit.toml` define o perfil, e o instalador o escolhe pelo `--model`.
- **Anotar o que foi aprendido** na nota do assunto no Second Brain,
  citando os registros em vez de copiá-los.
- Quem decide: o maker, o objetivo e o escopo; o agente, com registro,
  o que ficou em aberto; o agente, o como. Num time, a parte do maker
  vale quando as pessoas que o `docs/team.toml` indica aprovam o PR.
- **Priorizar antes de executar**, e dizer a ordem.
- **Consultar antes de conflitar** com uma decisão do maker. Nunca escolher
  um lado em silêncio.
- **Especificar antes de construir**, na medida do trabalho: critérios de
  aceitação que um teste confere, e o que o maker costuma deixar de fora.
- **A menor mudança completa** (o jeito do
  [ponytail](https://github.com/DietrichGebert/ponytail)): antes de
  escrever, parar no primeiro degrau que resolve: não precisa existir, já
  existe no código, a biblioteca padrão, uma dependência instalada, uma
  linha, e só então o mínimo. Nunca cortar validação, tratamento de erro,
  segurança ou acessibilidade. Todo relatório termina com o que ficou de
  fora e os riscos.
- **Padrões de engenharia** (`docs/engineering.md`): lógica separada de entrada e saída, falhas tratadas, nenhum
  segredo no repositório, um motivo para cada dependência.
- **Validar contra uma referência** e registrar o resultado.
- Nada some em silêncio: o que fica sem fazer ou muda de fase vai para
  o registro de pendências (`docs/backlog/deferred.tsv`), e o relatório diz
  qual item e para qual fase foi.
- **Uma fase só fecha com as pendências zeradas** (`scripts/check-backlog.py --phase`)
  e com a auditoria de segurança registrada (`scripts/security.py check --phase`).
- Em segurança, `docs/security` prevalece: um achado precisa de uma
  fronteira de confiança cruzada e de um resultado concreto. Crítico e
  alto são corrigidos antes do merge.
- **Ao fim de cada conjunto de atividades**, atualizar o inventário,
  as fontes do painel (o CI o registra depois do merge), o log do projeto (o quê, por
  quê, desdobramentos, consequências) e o `HISTORY.md` (uma linha por
  mudança, no estilo do HISTORY do Textpattern). No GitHub, os dois
  últimos são o título e a descrição de cada pull request, que o merge
  leva para a main e o `scripts/history.py` copia para os dois arquivos
  numa versão e quando uma fase fecha, então nenhum pull request os
  escreve. No GitLab e no Gitea, são fragmentos, um arquivo por pull
  request em `docs/log/` e `changes/`, que o `scripts/fragments.py`
  junta.
- **As decisões são do maker**, registradas com id, nunca apagadas.
- Testes: os da mudança durante o trabalho, todos uma vez no fim. Um
  bom teste para a lógica arriscada, não cobertura. Um bug se corrige
  com um teste que falha primeiro. Nunca afrouxados para passar.
- Trabalhar enxuto, na tarefa: ler só o que a tarefa toca. Tokens e a
  atenção do maker fazem parte do custo. Um `TODO` encontrado no caminho é
  informação, não tarefa.
- Nenhuma nota velha: todo `TODO`, `FIXME`, `XXX` ou `HACK` cita uma
  pendência aberta, `TODO(B-012)`, e sai quando ela fecha. Um atalho
  deliberado diz `shortcut: <limite>, <quando rever>`
  (`scripts/check-backlog.py` confere os dois).
- Uma lição vira proteção: uma verificação antes de uma regra, uma
  regra mais precisa antes de uma nova.
- Comentários e escrita: código que uma pessoa e um agente entendem
  lendo um arquivo só: um cabeçalho curto por arquivo, um contrato curto
  por item público e, dentro do corpo, só o porquê que o código não
  mostra; palavras simples, resultado primeiro; todo texto que o agente
  escreve passa pelo `scripts/check-prose.py` antes do commit ou do envio.

## As skills

O agente aplica cada uma no seu momento, sem perguntar antes. Você não
precisa chamá-las. A única exceção é a `build-prototype`, que pergunta.
Cada uma chega ao agente por três caminhos: a tabela
do `docs/guided.md`, para onde aponta a regra 2 do `AGENTS.md`; a descrição de cada skill,
pela qual Claude Code, Codex, Antigravity, Copilot, Cursor e Pi a
escolhem; e o relatório de estado no início da sessão, que diz a skill
que o estado pede (iniciar o projeto, fechar uma fase, dar guarda a uma
lição). Uma skill chama a seguinte: `plan-task-set` diz as skills que a
tarefa pede, `close-task-set` as revisões e os registros, `close-phase`
as auditorias.

Rodar uma skill gasta tokens do seu plano. A maioria é umas centenas de
linhas de leitura; as pesadas são as auditorias ao fechar uma fase, as
duas revisões antes de cada pull request e o protótipo, que escreve
código que vai para o lixo. No plano Pro, fechar uma fase ou fazer um
protótipo pode gastar uma parte visível do limite de cinco horas. Por
isso o protótipo espera o seu sim: o agente dá a estimativa de tempo do
agente e de tokens (das sessões do painel, quando há) ao lado da
estimativa de construir o item de verdade, e recomenda um dos dois. Uma
linha de `user-level/owner-defaults.md` muda isso para "construa sem
perguntar" ou "nenhum".

| Skill | Quando |
| --- | --- |
| `start-project` | Repositório recém-criado a partir do modelo, ou briefing de projeto novo: marcadores, objetivos, decisões, inventário, roteiro, verificação, e as regras, skills e verificações ajustadas à tecnologia |
| `plan-task-set` | Antes de qualquer trabalho: achar no plano, ver as decisões, achar o que não foi dito, priorizar |
| `specify-work` | Item cujo comportamento nenhuma referência define: critérios de aceitação, lacunas, suposições |
| `record-decision` | O maker decidiu, uma tarefa conflita com uma decisão, ou o agente resolveu o que ficou em aberto |
| `propose-change` | Num time, uma mudança precisa do acordo de outros: a proposta, antes do código quando o preço passa de `proposal_days`, quem precisa concordar, e o trabalho que segue enquanto isso |
| `split-work` | Num time, uma fase começa ou um projeto é planejado: itens que cabem numa sessão e num pull request, cada um com sua área e suas dependências, a base comum primeiro |
| `distribute-work` | Num time, itens sem dono, alguém ausente ou um claim parado: quem pega o quê por área, capacidade e dependências (`team.py suggest`), decidido pelo líder num pull request |
| `claim-work` | Num time, antes da primeira mudança de um item: `team.py claim` empurra o branch `item/id`, e o git recusa quem chega depois; recusa item de outro dono, dependência aberta ou claim acima do limite |
| `handoff-work` | Um item em andamento muda de mãos, ou uma sessão acaba com ele pela metade: a nota de passagem no pull request dele, para o próximo seguir no mesmo branch |
| `sync-with-main` | O main andou sob um branch em andamento (o estado, a etiqueta `needs-sync`, o `overlap.py`, ou antes da revisão): o main entra por merge, os conflitos se resolvem por regra, as verificações rodam de novo |
| `change-contract` | Muda um contrato sobre o qual outros constroem: expandir, migrar cada consumidor, contrair, cada passo um pull request que não quebra ninguém, com a versão elevada e os consumidores nomeados |
| `join-project` | Num time, chega uma pessoa ou uma máquina nova, ou o time muda: `coop-kit join` sem mexer em arquivo do projeto, e `coop-kit member` num pull request |
| `defer-work` | Algo ficou sem fazer ou mudou de fase |
| `validate-against-reference` | Antes de dar um comportamento por pronto |
| `ponytail-debt` | Um atalho deliberado no código: o comentário `shortcut:` com seu gatilho, e a lista deles |
| `interview-owner` | Um pedido ou objetivo vago, perguntado a quem pediu o trabalho (a partir do `start-project` e do `specify-work`), ou quando você pede para ser questionado: rodadas de perguntas numeradas sobre o produto, cada uma com a resposta recomendada |
| `build-prototype` | Proposta, com a estimativa de tempo e tokens, ao fim do `start-project` ou no `specify-work` quando há telas ou regras que você ainda não viu: um protótipo descartável num branch próprio, com o veredito registrado como decisão |
| `diagnose-bug` | Algo quebrou, um teste falha sem motivo claro, ou uma correção não segurou: um teste que reproduz o bug, hipóteses em ordem, a correção com um teste que falhou antes, a causa registrada |
| `write-setup-wizard` | Um passo que só você pode dar (uma conta, uma chave, um segredo, um painel): um roteiro que te guia e grava cada valor no lugar certo |
| `open-code-review` | Antes de um pull request cuja mudança precisa dela (`review.py classify`; um hook espera por ela), ou quando pedem uma revisão: cada arquivo da mudança pelas suas regras, apontamentos de crítico a baixo, as mudanças de comportamento, corrigidos e registrados para o painel |
| `ponytail-audit` | Ao fechar uma fase, ao adotar o kit num projeto em andamento, ou quando pedem uma auditoria: o repositório inteiro, em ordem de importância, virando pendências |
| `review-peer-change` | Num time, o pull request de outro membro para ler, ou uma segunda opinião de outro fornecedor: revisado pelas mesmas regras num worktree próprio e publicado como uma revisão que só comenta; a aprovação fica com a pessoa |
| `security-review` | Antes do último commit de cada conjunto de atividades, ou quando uma mudança toca uma fronteira de confiança: a segurança da mudança, cada achado conferido por um agente que não o encontrou; prevalece sobre as outras revisões em segurança |
| `security-audit` | Ao fechar uma fase (rápida, no que mudou), numa fase `Security audit` que o plano coloca antes de cada marco crítico, ao adotar o kit (padrão, o repositório inteiro), ou quando pedem uma auditoria de segurança; achados registrados em `docs/security/` |
| `close-task-set` | Fim de um PR, fase ou conversa: revisão, registros, verificações e relatório |
| `close-phase` | Fim de fase: pendências zeradas, verificações, previsão, decisões assumidas, lições |
| `release` | O criador pede uma versão: o histórico atualizado para a versão num pull request só dela, depois o commit do merge marcado com uma tag que diz quem lançou |
| `report-to-owner` | Qualquer relatório ou descrição de PR, para quem pediu, no idioma dessa pessoa |
| `fix-prose` | Antes de um texto que o agente escreveu entrar num commit ou ser enviado (uma página, o README, uma linha do HISTORY, uma mensagem de commit, um PR, um relatório), e sempre que o `scripts/check-prose.py` falha: como reescrever cada sinal de texto de IA ou trecho longo, passivo ou monótono que a checagem aponta, sem mudar o que o texto diz |
| `capture-lesson` | O maker corrigiu o agente, ou um erro se repetiu: a lição e a proteção |
| `update-brain` | O agente aprendeu algo que a próxima sessão vai precisar, ou o estado aponta uma nota talvez desatualizada: a nota do assunto no Second Brain |
| `update-from-template` | O dono pede um kit mais novo (é opcional), uma migração do kit original falta terminar, ou uma lição merece ir para o modelo |

Skills de fora não vêm no pacote. O `docs/kit.md` do modelo diz quando
vale a pena adicionar uma (por exemplo a `webapp-testing`, do
[anthropics/skills](https://github.com/anthropics/skills), num projeto com
interface web), como a licença é conferida e registrada, e que ela é lida
inteira antes, como código de um desconhecido. A `start-project` adiciona
só o que a tecnologia do projeto pede.

## Instalação

O [INSTALACAO.md](INSTALACAO.md) é o manual de instalação: o que é preciso, um projeto novo ou em andamento, a parte do GitHub e a atualização. Em
resumo:

| Comando | O que faz |
| --- | --- |
| `install.sh [PASTA]` | Descobre o agente, se roda no seu computador ou na nuvem, a pasta, o git, o host do remoto e o login no GitHub, diz o plano e faz depois que você concordar; pergunta só o que não consegue descobrir. É o que o `coop-kit` faz sem nenhum comando |
| `install.sh detect [PASTA]` | Só diz o que encontrou e o comando que rodaria |
| `install.sh new NOME` | Um projeto novo na pasta `NOME`: o modelo preenchido com os seus padrões, um repositório privado no GitHub (`--public`, `--no-github`), o primeiro commit enviado, a revisão automática ligada |
| `install.sh existing [PASTA]` | O kit num projeto em andamento, num branch `coop-kit`, sem sobrescrever nenhum arquivo: o seu `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.gitignore`, `.gitattributes` e `CODEOWNERS` recebem a parte do kit; um workflow de mesmo nome chega como `kit-NOME.yml`; depois o agente adota o kit (`start-project`) |
| `install.sh update [PASTA]` | O kit mais novo (`git pull`), as regras e skills dele para todos os seus projetos, e a versão do kit do projeto `PASTA` comparada com a mais nova |
| `install.sh github [PASTA]` | Só a parte do GitHub, `scripts/setup-github.sh`: o segredo `CLAUDE_CODE_OAUTH_TOKEN` e o ruleset da `main` |
| `install.sh user` | Só as regras e skills para todos os seus projetos, `user-level/install-user.sh` |
| `install.sh join [PASTA]` | Prepara você e esta máquina para trabalhar no projeto de um time que você clonou, como membro do `docs/team.toml`, sem mudar arquivo do projeto |
| `install.sh member add\|remove\|leader\|payer LOGIN [PASTA]` | Muda o time no `docs/team.toml` e no `.github/CODEOWNERS`, para um pull request; depois do merge, o `coop-kit github` protege a `main` para o time |

Com `--no-git`, o `new` e o `existing` instalam só os arquivos, sem
repositório: serve para uma pasta que você mantém sem git e para um
Projeto do Claude sem repositório. Com `--cross-review on` (também no
`update`), antes de cada pull request a CLI do outro fornecedor (Codex
ou Claude Code) também revisa a mudança. Sem a opção, o instalador
pergunta só num computador que tenha as duas.

Rode com a linha do começo rápido, que guarda o kit em `~/.coop-kit` e
cria o comando `coop-kit` (`curl ... | sh -s -- new meu-projeto` já dá o
comando direto), ou a partir de uma cópia do kit (`git clone
https://github.com/brahm/project-kit-co-op coop-kit`, depois
`coop-kit/install.sh ...`). Todo comando pode ser rodado de novo: o que
já foi feito é mantido e o que falta é feito.

### O que o instalador prepara para cada agente

O `init-project.sh`, que o instalador roda, prepara cada agente
(`--tools all` por padrão, ou uma lista como `--tools claude,codex`):

| Agente | O que ele lê | O que o script faz |
| --- | --- | --- |
| Claude Code | `CLAUDE.md` (que importa o `AGENTS.md`), `.claude/skills/` e `.claude/settings.json` (os hooks que mostram o estado no início da sessão, passam as regras a cada subagente, lembram do Second Brain e registram a sessão para o painel quando o agente para, recusam um pull request sem revisão de código, e os scripts de verificação liberados) | Mantém |
| Codex CLI (e o Codex no ChatGPT) | `AGENTS.md`; skills em `.agents/skills/`; hooks em `.codex/hooks.json` | Liga `.agents/skills` a `.claude/skills`; escreve os hooks que mostram o estado no início da sessão, registram cada sessão para o painel e recusam um pull request sem revisão de código (confie neles uma vez em `/hooks`) |
| Pi | `AGENTS.md`; skills em `.pi/skills/`; extensões em `.pi/extensions/` | Liga `.pi/skills` a `.claude/skills`; escreve a extensão que mostra o estado no início da sessão e recusa um pull request sem revisão de código (o Pi carrega as skills e a extensão depois que você confia no projeto) |
| OpenCode | `AGENTS.md`, skills em `.claude/skills/`, plugins em `.opencode/plugins/` | Escreve o plugin que dá o estado em cada sessão e recusa um pull request sem revisão de código |
| Antigravity (app e CLI `agy`; o Gemini CLI não atende mais os planos Google AI) | `AGENTS.md`; skills em `.agents/skills/`; hooks em `.agents/hooks.json` | Liga `.agents/skills`; cria os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código. `--tools gemini` dá esses arquivos |
| GitHub Copilot | `.github/copilot-instructions.md`, `AGENTS.md`, skills em `.claude/skills/` e `.github/hooks/` | Cria um apontador e os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código |
| Cursor | `AGENTS.md`, `.cursor/rules/`, skills em `.agents/skills/` e `.cursor/hooks.json` | Liga `.agents/skills`; cria uma regra apontando para o `AGENTS.md` e os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código |
| Outros (Aider, Zed, Amp, Jules...) | Em geral `AGENTS.md`; se não, aponte para ele (Aider: `--read AGENTS.md`) | Nada; o hook `pre-push` do git avisa de uma mudança sem revisão de código |

No Windows, rode no WSL ([INSTALACAO.md](INSTALACAO.md#windows)). O
Claude Code pergunta uma vez se você confia na pasta. Aceite, senão os
scripts liberados do projeto continuam pedindo permissão. Um agente sem
hook de início de sessão roda `python3 scripts/status.py` primeiro, como
diz a regra 1 do `AGENTS.md`.

Na nuvem (uma sessão do Claude Code na nuvem ou uma thread de um Projeto
do Claude), o instalador coloca o kit num branch do repositório clonado
lá e deixa a parte do GitHub para um terminal seu. Um Projeto do Claude
sem repositório recebe o kit como arquivos, sem git, e uma linha para
acrescentar às instruções do Projeto, para que toda thread siga o kit.
Uma thread de Projeto não roda hooks: ela mesma roda
`python3 scripts/status.py` e `scripts/check-all.sh`.

### Outros modelos e IA local

O kit também roda nos modelos de outros fornecedores e num modelo servido
no seu próprio computador. Quanto dele roda depende do agente:

| O caminho | O que do kit roda | O que fica de fora |
| --- | --- | --- |
| Claude Code apontado para OpenRouter, DeepSeek, Z.ai (GLM), Kimi ou MiniMax (`ANTHROPIC_BASE_URL`) | Tudo, inclusive todos os hooks | O Claude Code é feito para os modelos do Claude; o fornecedor cobra o plano ou os tokens dele |
| Claude Code num modelo local (`ollama launch claude`) | Tudo | Um modelo que use ferramentas, com pelo menos 64 mil tokens de contexto; o ritmo do seu hardware |
| Pi ou OpenCode, com qualquer fornecedor ou um modelo local | As regras, as skills, o estado e a trava, pela extensão ou pelo plugin do kit | O registro de cada sessão no painel |

Em todos os casos a revisão automática no CI roda no Claude, com o token
de um plano do Claude (sem ele, é pulada com um aviso), e a revisão
cruzada pede ao Claude ou ao Codex, nos planos deles, nunca ao fornecedor
para o qual o agente aponta. O [OUTROS-MODELOS.md](OUTROS-MODELOS.md) tem os
detalhes: o endereço e a chave de cada fornecedor, os modelos locais e uma
tabela do que cada caso deixa de fora.

### Claude desktop e ChatGPT desktop (sem repositório)

1. Claude: Configurações > Capacidades > Skills, e envie cada .zip de
   `desktop/claude-skills/`. Os Projetos do ChatGPT não aceitam skills:
   peça para seguir uma skill pelo nome e anexe o `SKILL.md` dela.
2. Num Projeto, cole `desktop/project-instructions.md` (abaixo da linha)
   nas instruções e adicione como arquivos as páginas de `docs` que usar.
3. A aba Claude Code do Claude desktop, e o Codex, trabalham num
   repositório: use o modelo como acima.

Num chat sem terminal, o prompt de instalação faz o passo 2 por você:
pergunta o que é o projeto e preenche as instruções para você colar.

## Trabalhar em time

O líder começa o projeto, ou assume um em andamento, e nomeia os outros;
cada pessoa trabalha no seu clone, na sua conta e com o seu agente.

1. Começar. `coop-kit new NOME --member LOGIN` cria o projeto com o
   time em `docs/team.toml`. Depois, `coop-kit member add LOGIN` adiciona
   uma pessoa num pull request. A partir de dois membros, a `main` pede a
   aprovação de outra pessoa e code owners com um segundo dono, e o time
   escolhe de quem é a conta que paga a revisão automática.
2. Entrar. A pessoa nova clona o repositório e roda `coop-kit join`:
   ele confere que ela está no `docs/team.toml`, instala o driver de merge
   dos registros e oferece as regras para o usuário dela, sem mudar
   nenhum arquivo do projeto.
3. Combinar. Uma mudança de escopo, uma decisão, o plano, a
   arquitetura, as regras ou uma dependência é uma classe de mudança, e o
   check `Agreement` segura o pull request até que as pessoas que o
   `docs/team.toml` nomeia para aquela classe aprovem. Uma mudança que
   custa mais que `proposal_days` vai antes como proposta
   (`propose-change`), e o trabalho continua enquanto isso. Um líder em
   silêncio além de `response_days` deixa os outros combinarem.
4. Dividir. `split-work` quebra uma fase em itens que cabem numa
   sessão e num pull request; `distribute-work` propõe quem pega cada um
   por área, capacidade e dependências (`team.py suggest`), e o líder
   decide num pull request. `claim-work` pega um item empurrando o branch
   `item/ID`, e o git recusa quem chega depois; `handoff-work` passa um
   item adiante, e `sync-with-main` traz o que os outros já juntaram.
5. Acompanhar. O painel mostra quem está em quê, a divisão, o ritmo e
   a carga de cada pessoa, e de quem é a vez. No computador de um membro,
   `python3 scripts/dashboard.py --serve` também pega, devolve, distribui
   e aprova pelo git daquela pessoa.
6. Onde. GitHub, GitLab e Gitea, com o que cada um garante em
   [docs/parity.md](docs/parity.md). Um projeto do kit original passa
   para ele com `coop-kit migrate`, com a história mantida.

Os registros nunca dão conflito no merge: cada pull request escreve os
próprios arquivos, e um driver de merge junta as tabelas pelo id. O
[Manual do time](https://brahm.github.io/project-kit-co-op/manual/time/)
mostra o passo a passo num projeto de exemplo.

## Uso

Você conversa com o agente como faria com um colega, e o kit cuida do
que uma pessoa sozinha costuma esquecer.

| Você | O agente |
| --- | --- |
| Diz o que quer, com as suas palavras | Acha no plano, prioriza, escreve critérios de aceitação onde nada define o comportamento, constrói, testa e mantém os registros |
| Lê o relatório | Começa pelo resultado, depois o que conferiu, as decisões que assumiu, e o que ficou sem fazer e para qual fase foi |
| Confirma ou troca uma decisão assumida ("a D-007 está ok", "use Postgres, não SQLite") | Registra, e muda o plano, a especificação e o código que dependiam dela |
| Corrige o agente | Corrige o erro, registra a lição em `docs/lessons.md` e cria a verificação ou a regra que o evita |
| Diz que uma fase acabou, ou deixa ela terminar | Zera as pendências da fase, corrige a previsão e pergunta sobre as decisões ainda assumidas |
| Diz que o modelo mudou | Traz as regras, skills e verificações novas para o projeto sem perder o que foi ajustado nele |

O que você vai olhar, além dos relatórios:

- O painel: `python3 scripts/dashboard.py --out painel.html` e abra o
  arquivo. Ele tem três visões. A visão **Hoje** diz em uma frase como o projeto
  está, mostra o prazo, o escopo, o custo e a confiança, o que o agente
  faz agora, o que espera por você (cada ponto com a frase pronta para
  responder ao agente) e o trabalho feito e por vir. A visão **Escopo e
  decisões** traz o combinado, cada item na sua fase, cada mudança de
  escopo com o preço em itens, prazo e tokens, e as pendências. A visão
  **Custo e confiança** traz os tokens, quanto custariam a preço de API e para
  onde foram, quanto falta gastar, os testes, as revisões de código, a
  segurança, os riscos e os atalhos deliberados no código. O painel é
  escrito para quem não lê código, com um glossário e, ao lado de cada
  número, o que fazer com ele. Uma mudança de escopo é registrada com o
  motivo (`scripts/dashboard.py --scope`), e as verificações falham
  enquanto faltar uma. Sai em inglês ou português
  (`docs/dashboard/config.toml`), abre no tema claro, e um link guarda a
  escolha entre claro, escuro e automático. Com `web_fonts = false` no
  mesmo arquivo, ele usa as fontes do sistema em vez do Google Fonts. O
  `.github/workflows/dashboard.yml`
  publica no GitHub Pages; `--artifact` gera um fragmento para uma página
  hospedada, como um Artifact do claude.ai.
- O estado em poucas linhas: `python3 scripts/status.py`, o mesmo
  resumo que o agente lê ao começar uma sessão.
- Todas as verificações: `scripts/check-all.sh`, as mesmas do CI. Falha
  com teste quebrado, link quebrado, id que não existe, painel sem
  registro, mudança sem linha no HISTORY ou sem entrada no log do projeto,
  e arquivo sem licença.
- A revisão automática: um comentário em cada pull request,
  atualizado a cada push: aprovada, aprovada com pontos para ler, ou
  bloqueada, com a cobertura, a severidade, o arquivo, as linhas e a
  sugestão de cada apontamento, e as mudanças de comportamento.
  Roda no seu plano Claude Pro ou Max. O instalador liga a revisão. Num
  projeto feito de outro jeito, rode `scripts/setup-github.sh`, que salva
  o token do `claude setup-token` como o segredo `CLAUDE_CODE_OAUTH_TOKEN`
  e torna obrigatória a verificação `Review` na `main`, com "Require
  review from Code Owners", para que um pull request não consiga desligar
  a revisão para si mesmo (`docs/kit.md` do modelo, "The automatic
  review"). Sem o segredo, a revisão é pulada com um aviso.
- Os registros: `docs/decisions.md`, `docs/backlog/deferred.tsv`,
  `docs/project-log.md`, `docs/lessons.md` e `HISTORY.md`. No GitHub, o
  log e o HISTORY vêm do título e da descrição de cada pull request
  (`scripts/history.py`); no GitLab e no Gitea, de `docs/log/` e
  `changes/`.
- O que o projeto sabe: `python3 scripts/brain.py find PALAVRAS`, ou
  o índice de notas em `docs/brain/README.md`. As notas são Markdown
  puro, então também abrem como cofre no Obsidian ou em qualquer editor.

Atualizar um projeto é opcional ([Um ponto de partida](#um-ponto-de-partida)).
Quando o time quiser uma versão mais nova, rode `install.sh update` nele e
depois diga ao agente "atualize o kit". Ele traz as regras, as skills e as
verificações novas sem perder o que foi ajustado ao projeto
([INSTALACAO.md](INSTALACAO.md#atualizar)).

## Alterar o kit

O `AGENTS.md` da raiz tem as regras para trabalhar no kit, e o
`HISTORY.md` as versões. Depois de uma mudança, `tools/build-kit.py`
refaz os .zip das skills e a cópia da revisão automática do próprio kit.
Os pull requests do kit são revisados como os de um projeto, depois que o
secret `CLAUDE_CODE_OAUTH_TOKEN` for cadastrado no repositório do kit. O
`tools/test-kit.sh` cria um projeto a partir
do modelo numa pasta temporária, roda as verificações e testa cada
proteção contra o erro que ela existe para pegar. O CI roda o mesmo
teste.

O Co-op é um fork do original a partir da versão 1.23.1: o
[docs/upstream.md](docs/upstream.md) registra o que foi importado e o
que foi mudado até o fork.

A página em `site/` é montada pelo `tools/build-site.py` e publicada
em <https://brahm.github.io/project-kit-co-op/> pelo workflow Dashboard, com o painel em
`dashboard/`. O build lê a versão do `HISTORY.md`, as skills do modelo e os grupos delas
da tabela do `README.md`, e os créditos da seção Credits do mesmo
arquivo; uma mudança em qualquer um deles chega à página sem editá-la.

## Confira os caminhos de cada ferramenta

Os agentes mudam com frequência onde leem instruções e skills. O pacote foi
conferido em 16/11/2026; se um agente não pegar o seu arquivo, veja onde
ele lê hoje e mude o link.

## De onde veio, e o que ficou de fora

O Project Kit Co-op é feito a partir do [Project Kit](https://github.com/brahm/project-kit)
1.23.1, do mesmo autor, e é um fork dele a partir dessa versão. O original veio
do Desk:

As regras, os documentos, o registro de pendências, o painel e o script
vêm do repositório do [Desk](https://brahm.github.io/desk/), tornados genéricos. Ficou de fora o que é só
daquele projeto: objetivos e decisões, inventários e matrizes de paridade,
arquitetura e regras de camadas, catálogo de extensões ODF, testes de
interface, fuzzing, Flatpak, site e mockups. Aparecem aqui só como a regra
geral que seguiam ("padrões primeiro, toda extensão documentada";
"respeitar as fronteiras da arquitetura"). O Desk não tinha um guia de tom de voz separado. O `docs/writing-style.md` foi escrito a partir do estilo
dos documentos dele e das suas regras de relatório. Também não tinha
modelos de PR e de issue: os daqui seguem o CONTRIBUTING.md dele.

## Créditos

O Project Kit e o Project Kit Co-op foram idealizados por
[Wagner Brahm](https://github.com/brahm), que também escreveu o conjunto
de regras em que eles se apoiam, vindo das boas práticas de uma carreira em
desenvolvimento de software. As fontes abaixo deram ao kit as suas skills
e os seus métodos.

O jeito de escrever código, a auditoria, a lista de atalhos, o checklist
da revisão e as métricas de sessão do painel adaptam o
[ponytail](https://github.com/DietrichGebert/ponytail), de Dietrich
Gebert, sob a licença MIT. A revisão de código, suas regras por arquivo e
suas métricas adaptam o
[open-code-review](https://github.com/alibaba/open-code-review), da
Alibaba, sob a licença Apache 2.0, e usam a CLI `ocr` dele quando ela
está instalada. O painel cita os dois no rodapé, e em nenhum outro lugar.

A revisão e a auditoria de segurança (`security-audit`, `security-review`)
adaptam o [security-audit](https://github.com/cloudflare/security-audit-skill),
da Cloudflare, Inc., sob a licença MIT. O texto original fica como está,
com a licença, na pasta da skill. O painel o cita no rodapé.

A entrevista com o maker, o protótipo, o diagnóstico de bugs e o roteiro
de configuração (`interview-owner`, `build-prototype`, `diagnose-bug`,
`write-setup-wizard`) adaptam as skills `grilling`, `prototype`,
`diagnosing-bugs` e `wizard` do
[mattpocock/skills](https://github.com/mattpocock/skills), de Matt Pocock,
sob a licença MIT. O painel o cita no rodapé.

Os sinais de texto de IA que o `scripts/check-prose.py` reprova e a skill
`fix-prose` reescreve vêm do Project Kit original 2.0.10, a partir do guia
[Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing)
da Wikipédia, de *The Elements of Style* de William Strunk (1918, domínio
público) e dos princípios do ASD-STE100. Da versão 0.1.0 à 1.0.0, esse
papel foi do [humanizer](https://github.com/blader/humanizer), de Siqi
Chen (blader), sob a licença MIT.

As regras contra `TODO`s esquecidos e trabalho fora da tarefa vêm do
artigo ["Agent distraction"](https://developers.googleblog.com/agent-distraction/),
do Google. A revisão automática de cada pull request no CI roda o
[claude-code-action](https://github.com/anthropics/claude-code-action),
da Anthropic, sob a licença MIT.

O grafo do código, opcional, é montado pelo
[Graphify](https://github.com/Graphify-Labs/graphify), da Graphify Labs,
sob a licença Apache 2.0: o `scripts/code-graph.sh` roda uma versão fixa
dele pelo `uvx`, só a partir do código, sem modelo. Nada dele é copiado
para o kit.

## Licença

O kit está sob a [licença MIT](LICENSE). Um projeto criado a partir do
modelo não fica preso a ela: o `init-project.sh` pergunta a licença do
próprio projeto e a registra no `REUSE.toml` e em `LICENSES/` do projeto.
As skills adaptadas das fontes acima guardam a própria licença na sua
pasta, e o `LICENSES/` do modelo traz os textos MIT e Apache 2.0 sob os
quais elas estão.
