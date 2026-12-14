# Instalar e atualizar o kit

(English: [INSTALL.md](INSTALL.md).)

O Project Kit Co-op é o ponto de partida para projetos que um time faz
com agentes de código. Este manual de instalação é para o maker que instala o kit, e cobre os três
casos: um projeto novo, um projeto que já está em andamento, e uma
atualização, que é opcional. O jeito mais simples é um prompt para
o seu agente de código; por baixo, tudo é feito por um script só, o
`install.sh`, no seu próprio computador. Tudo roda no seu plano Claude
Pro ou Max, sem chave de API. Para rodar nos modelos de outro fornecedor
ou num modelo do seu computador, veja o
[OUTROS-MODELOS.md](OUTROS-MODELOS.md). A página
[Guias](https://brahm.github.io/project-kit-co-op/guias/) mostra cada caso passo
a passo, com os comandos para copiar e uma ilustração de cada tela em que
você age, e o
[Manual do time](https://brahm.github.io/project-kit-co-op/manual/time/)
mostra um time trabalhando.

O que se instala é um harness para o agente, com os hooks, as
verificações e a revisão que o seguram, e os registros que fazem o
grounding dele no que o projeto já sabe. O
[LEIA-ME](LEIA-ME.md#harness-e-grounding) explica os dois termos. Os hooks
fazem parte do que o instalador prepara. Num agente ou app que não roda
nenhum, o resto depende de o agente seguir as regras, e num repositório
no GitHub o CI continua conferindo cada pull request.

O kit é um ponto de partida. Depois que um projeto começou com ele, ou
o adotou, o projeto cresce a partir dali: o time muda as regras,
acrescenta funcionalidades ou tira o que não quer. Ele não precisa de um
kit mais novo para continuar funcionando. Quando você pede uma revisão
de código ou uma auditoria de segurança, o agente procura bugs e
problemas de segurança no projeto inteiro, inclusive nos arquivos do
próprio kit. Atualizar continua possível ("Atualizar", abaixo), e é uma
escolha do time. Comece cada projeto novo pelo kit mais novo: o
`install.sh new`, o `existing` e o `auto` o trazem primeiro.

## O que é preciso

- `bash`, `git` e Python 3.11 ou mais novo, no Linux, no macOS, ou no
  Windows dentro do WSL (veja "Windows", abaixo).
- A linha de comando do GitHub, o [`gh`](https://cli.github.com), para a
  parte do GitHub (o repositório, o segredo e as regras da `main`). Se ele
  não estiver logado, o instalador roda o `gh auth login` para você, e
  acrescenta a permissão `workflow`, que o envio dos workflows do kit
  exige.
- O Claude Code, para o `claude setup-token`, se você quer que a revisão
  automática de cada pull request rode no seu plano Claude Pro ou Max. Sem
  ele, o instalador pede para colar um token feito em outro computador, ou
  pula esse passo.
- Opcional: a CLI `ocr` (`npm install -g @alibaba-group/open-code-review`,
  com Node.js), que escolhe com exatidão os arquivos e as regras de cada
  revisão de código; sem ela, a revisão usa o git. Não precisa de chave
  de API.
- Opcional: o [`reuse`](https://reuse.software), para a verificação de
  licenças (`pipx install reuse`).
- Opcional: o [`uv`](https://docs.astral.sh/uv/), com o qual as sessões
  do projeto montam um grafo do código (`scripts/code-graph.sh`, com o
  Graphify) e perguntam a ele como o código se encaixa, em vez de ler
  tudo. Nada a instalar no projeto, nenhum hook, nenhum serviço; sem o
  `uv`, o agente lê o código direto.
- Opcional: as CLIs de dois fornecedores, `claude` (Claude Code) e
  `codex` (Codex), cada uma logada com o seu plano, para a revisão
  cruzada: antes de cada pull request o outro fornecedor também revisa a
  mudança. Como prepará-las está em [Preparar a revisão cruzada](#preparar-a-revisão-cruzada);
  o instalador só pergunta quando encontra as duas prontas.
- Opcional, no lugar de um plano do Claude ou ao lado dele: os modelos de
  outro fornecedor (OpenRouter, DeepSeek, GLM, Kimi, MiniMax) ou um
  modelo no seu computador (Ollama), com o Claude Code, o Pi ou o
  OpenCode. O que cada um roda do kit, e o que deixa de fora, está no
  [OUTROS-MODELOS.md](OUTROS-MODELOS.md).

## A partir de um prompt (o mais simples)

Abra o seu agente de código onde o projeto está: uma pasta vazia para
um projeto novo, o projeto que você já tem, ou um Projeto do Claude.
Serve qualquer um destes: Claude Code, Codex, Antigravity, Copilot,
Cursor, OpenCode ou Pi, no terminal ou num app desktop (a aba Code do app
do Claude, o app do Codex, o Cursor, o VS Code), e também uma thread de
um Projeto do Claude. Você não precisa informar pasta nem repositório.
Cole:

```text
Instale o Project Kit Co-op (https://github.com/brahm/project-kit-co-op) nesta pasta:
leia https://raw.githubusercontent.com/brahm/project-kit-co-op/main/INSTALL-AGENT.md
e siga o procedimento. O que eu quero construir: ...
```

(Num projeto em andamento, deixe de fora a última frase.) O agente baixa
o kit em `~/.coop-kit` e roda o `install.sh detect`, que descobre o
agente, se ele roda no seu computador ou na nuvem, a pasta ou o
repositório em que foi aberto (num Projeto do Claude sem repositório, os
arquivos do Projeto), o git e o remoto, e o seu login no GitHub. Ele
pergunta uma vez só o que não consegue descobrir, roda o
`install.sh auto` com todos os valores e, na mesma conversa, começa o
projeto a partir do seu briefing ou adota o kit no seu código. Para
atualizar, o que é opcional, cole o mesmo prompt num projeto que já tem
o kit: ele roda o
`install.sh update` e a skill `update-from-template`. Um projeto do
Project Kit original fica como está, e o agente avisa: passá-lo para o
Co-op é o `coop-kit migrate` ([abaixo](#do-project-kit-original)).

Antes de tudo, o agente confere onde está rodando:

- **No Windows**, o kit fica no WSL. Se o WSL existe, o agente roda o
  instalador por ele e avisa para você abrir o agente dentro do WSL dali
  em diante; se não existe, ele pede que você rode `wsl --install` e cole
  o prompt de novo (veja "Windows" abaixo).
- **Num chat sem terminal** (um chat do Claude ou do ChatGPT, por
  exemplo), não há como instalar: o agente preenche as instruções de
  Projeto do kit para você colar (`desktop/project-instructions.md`),
  indica as skills zipadas para o Claude e diz qual agente abrir para ter
  o kit completo.
- **Numa thread de um Projeto do Claude sem repositório**, o kit entra
  como arquivos nos arquivos do Projeto, sem git, e o agente passa uma
  linha para você acrescentar às instruções do Projeto, para que toda
  thread siga o kit. As threads na nuvem não rodam hooks: elas mesmas
  rodam as verificações.
- **Na nuvem com um repositório** (uma thread de Projeto do Claude ou uma
  sessão na nuvem), o kit vai para um branch, e o agente passa o comando
  da parte do GitHub, que precisa do seu próprio terminal.
- **Com um remoto que não é o GitHub** (GitLab, Gitea), tudo é instalado
  menos a revisão automática e as regras da `main`, que a parte do
  GitHub prepara. No GitLab e no Gitea, o `coop-kit gitlab` ou o
  `coop-kit gitea` as prepara depois ([A parte do GitLab](#a-parte-do-gitlab),
  [A parte do Gitea](#a-parte-do-gitea)).

Dois passos ficam com você, num terminal seu, porque são interativos e o
agente não consegue digitar neles:

- `gh auth login -h github.com -s workflow`, só se o `gh` não estiver
  logado (o agente avisa).
- `scripts/setup-github.sh`, na raiz do projeto, para salvar o token do
  seu plano Claude para a revisão automática. Ele oferece rodar o `claude
  setup-token` e lê o token sem mostrá-lo, então o token nunca passa pela
  conversa. Não cole o token no chat.

O procedimento que o agente segue está no
[INSTALL-AGENT.md](INSTALL-AGENT.md). As seções abaixo são os mesmos
passos à mão.

## Preparar a revisão cruzada

A revisão cruzada é opcional: antes de cada pull request, o modelo do
outro fornecedor também revisa a mudança, como uma segunda opinião que
o agente confere como as próprias (`docs/kit.md` do projeto, "The cross
review"). Ela pede um plano em cada fornecedor, um Claude Pro ou Max e
um ChatGPT com Codex (Plus ou Pro), e as duas ferramentas de linha de
comando logadas no computador onde você trabalha. Uma thread ou sessão
na nuvem começa cada vez numa máquina nova, sem nenhum dos dois logins,
então a revisão cruzada roda só no seu computador. Com um plano só, pule
esta seção: nada mais no kit depende dela.

Faça uma vez, antes de instalar o kit ou a qualquer momento depois, no
terminal onde o seu agente roda (no WSL, no Windows):

1. **Instale o Claude Code**, se ainda não tiver (`claude --version`):

   ```sh
   curl -fsSL https://claude.ai/install.sh | bash   # ou: brew install --cask claude-code
   ```

2. **Instale o Codex**, se ainda não tiver (`codex --version`):

   ```sh
   npm install -g @openai/codex                     # ou: brew install --cask codex
   ```

3. Entre em cada um com o seu plano. Os dois abrem o navegador.

   ```sh
   claude auth login      # a conta do seu plano Claude Pro ou Max
   codex login            # escolha "Sign in with ChatGPT"
   ```

   Entre no Codex com o ChatGPT, não com uma chave de API: a revisão
   cruzada recusa um Codex logado com chave, porque a chave cobra cada
   revisão por uso. Pelo mesmo motivo, ela ignora `ANTHROPIC_API_KEY`,
   `OPENAI_API_KEY` e `CODEX_API_KEY` no seu terminal.
4. Confira. Na pasta do projeto, `coop-kit detect` mostra
   `Cross review: ready` quando os dois estão logados. Senão, diz o que
   falta, como `codex not signed in with ChatGPT (codex login)`.
5. Ligue. O instalador pergunta quando encontra os dois prontos
   (`coop-kit`, `coop-kit new NOME`, `coop-kit existing`). Num
   projeto que já tem o kit, `coop-kit update --cross-review on` na
   pasta dele, ou `cross_review = true` no `docs/review.toml`.
   `--cross-review off` desliga.

Cada revisão leva alguns minutos do plano do revisor. Quando um login
expira, a revisão avisa, pula a segunda opinião e segue; entre de novo
com o comando do passo 3.

## Como pegar o instalador

Uma linha, num terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh
```

Ele confere o `git`, o `bash` e o `python3` (e diz como instalar o que
faltar), guarda o kit em `~/.coop-kit` (ou `COOP_KIT_HOME`), atualizando
se ele já estiver lá, cria o comando `coop-kit` em `~/.local/bin` (e
põe essa pasta no PATH, no arquivo que um terminal novo lê) e instala na
pasta atual (`install.sh auto`): diz o que encontrou (uma pasta vazia,
um projeto em andamento, um projeto com o kit; o git, o remoto, o login
no GitHub) e o que vai fazer, pergunta só o que não consegue descobrir,
e faz depois que você concordar. Na sua pasta pessoal, ele pergunta o
nome de um projeto novo e cria a pasta dele ali. O idioma e o fuso do
seu sistema respondem duas das perguntas: um computador em português do
Brasil recebe relatórios e painel em português. `coop-kit detect` só
diz. Para escolher o comando você mesmo, acrescente-o depois de
`sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit-co-op/main/install.sh | sh -s -- new meu-projeto
```

Daqui em diante, `install.sh` quer dizer o comando `coop-kit`, ou o
`install.sh` de uma cópia do kit (`git clone
https://github.com/brahm/project-kit-co-op coop-kit`), se você preferir
uma. O `coop-kit new`, o `coop-kit existing` e o `coop-kit` sozinho
primeiro levam o `~/.coop-kit` ao kit mais novo, para que cada projeto
comece por ele. Uma cópia sua fica como está: rode `git pull` nela antes
de um projeto novo.

## O que o instalador descobre

Sem nenhum comando, o `install.sh` olha antes de perguntar (o
`install.sh auto` é a mesma coisa). O `install.sh detect` mostra o que
encontrou e o comando que rodaria, e não muda nada. Uma saída
ilustrativa:

```console
$ coop-kit detect
Agent:        you, at a terminal
Where:        on this computer
Folder:       /home/ana/projetos/meu-site (has files)
Git:          repository, remote on github (ana/meu-site)
GitHub CLI:   signed in
Team:         you alone, as the leader (--member LOGIN adds another person)
Cross review: not offered: it needs both claude and codex installed here
Plan:         install.sh existing /home/ana/projetos/meu-site
```

Uma linha `Note:` diz o que ficou de fora e por quê, e uma linha
`To ask:` o que só você pode dizer, como o nome de um projeto criado nos
arquivos de um Projeto do Claude. Uma linha `Models:` aparece quando o
Claude Code aponta para outro fornecedor ou para um modelo no seu
computador ([OUTROS-MODELOS.md](OUTROS-MODELOS.md)).

| Ele encontra | Ele faz |
| --- | --- |
| Uma pasta vazia, ou um nome que ainda não é pasta | Um projeto novo (`install.sh new`, abaixo) |
| Uma pasta com arquivos | O kit num projeto em andamento (`install.sh existing`, abaixo) |
| Uma pasta com `docs/kit.md` | Uma atualização (`install.sh update`, abaixo) |
| Uma pasta com arquivos e sem git, no seu computador | Pergunta se pode transformá-la em repositório (`git init`); se você disser não, só os arquivos (`--no-git`) |
| Uma thread de um Projeto do Claude sem repositório | Só os arquivos, nos arquivos do Projeto, e a linha para acrescentar às instruções do Projeto |
| A nuvem, ou o Cowork | O mesmo, no repositório clonado lá, ou só os arquivos quando não há git. Sem a parte do GitHub: rode `install.sh github` depois, num terminal seu |
| Um remoto no GitLab, no Gitea ou em outro host | Tudo menos a parte do GitHub |
| O `gh` ausente ou sem login | A parte do GitHub é pulada: `gh auth login -h github.com -s workflow`, depois `install.sh github`. (O `install.sh new` e o `existing`, quando você dá o comando num terminal, fazem o login para você) |

## Windows

O kit roda no WSL, o Linux de dentro do Windows. Uma vez, no PowerShell:

```powershell
wsl --install
```

Reinicie se ele pedir, abra o "Ubuntu" pelo menu Iniciar, instale as
ferramentas (`sudo apt install git python3`, e o `gh` como manda
https://cli.github.com) e rode a linha acima lá. Guarde os seus projetos
na sua pasta do WSL (`cd ~`): em `/mnt/c` eles funcionam, mas mais
devagar. O Claude Code, o VS Code e os outros agentes abrem pastas do WSL
direto. O instalador recusa o Git Bash, o MSYS e o Cygwin e explica isso.

## Um projeto novo

```sh
install.sh new meu-projeto
```

Na ordem, ele:

1. Copia o modelo para a pasta `meu-projeto` e roda nela o
   `init-project.sh`. O seu nome, idiomas, fuso horário e licença vêm dos
   seus padrões (veja "As suas regras para todos os projetos", abaixo) ou das opções que você der;
   o que ainda faltar, ele pergunta.
2. Faz o primeiro commit, na `main`.
3. Cria o repositório `sua-conta/meu-projeto` no GitHub, privado, e envia
   a `main` para ele.
4. Liga a revisão automática (`scripts/setup-github.sh`, abaixo): oferece
   rodar o `claude setup-token`, pede para você colar o token sem
   mostrá-lo na tela, salva como o segredo `CLAUDE_CODE_OAUTH_TOKEN` e
   protege a `main`.
5. Oferece instalar as regras e as skills do kit para todos os seus projetos, se
   ainda não estiverem lá.

Depois abra o agente na pasta e diga o que você quer construir:

```sh
cd meu-projeto && claude
```

Ele vê que o projeto não foi iniciado e o planeja com você (a skill
`start-project`).

Opções úteis: `--member LOGIN` uma vez para cada outra pessoa do time (a
partir de dois membros, o `main` exige a aprovação de outra pessoa),
`--leader LOGIN` quando quem lidera não é você, `--public` para um repositório público, `--github-owner ORG`
para criá-lo numa organização, `--no-github` para ficar só no seu
computador, `--no-git` para manter os arquivos sem repositório git,
`--cross-review on` para uma segunda revisão pelo outro fornecedor,
`--model sonnet` (ou o modelo que fará a maior parte do trabalho) para
escolher o perfil das regras (`docs/kit.md`, "Profiles"),
`--summary "uma ferramenta que ..."`, `--tools claude,codex`
para os agentes que você usa (`claude`, `codex`, `pi`, `opencode`,
`antigravity`, `copilot`, `cursor`; todos por padrão), `--copy` se os links derem problema. `install.sh --help`
lista todas.

Se algo falhar no meio (sem rede, um erro no token), corrija e rode o
mesmo comando de novo: os passos já feitos são mantidos.

## Um projeto em andamento

Na pasta do projeto, ou indicando a pasta:

```sh
install.sh existing            # ou: install.sh existing caminho/do/projeto
```

Ele nunca sobrescreve um arquivo seu:

| O seu arquivo | O que o instalador faz |
| --- | --- |
| Não existe | Acrescenta o do kit |
| `AGENTS.md` | Acrescenta as regras do kit no fim, entre linhas marcadoras |
| `CLAUDE.md` | Acrescenta a importação do `AGENTS.md`, se não tiver |
| `.claude/settings.json` | Junta as permissões e os hooks do kit aos seus |
| `.gitignore`, `.gitattributes`, `.github/CODEOWNERS` | Acrescenta as linhas que faltam |
| Um workflow com o nome de um do kit (`checks.yml`) | Acrescenta o do kit como `kit-checks.yml` |
| Qualquer outro arquivo (`README.md`, `docs/README.md`...) | Mantém o seu e o lista |

Uma pasta sem git recebe só os arquivos com `--no-git`; sem essa opção,
o `install.sh auto` oferece transformá-la em repositório antes.
Com a árvore de trabalho limpa, o kit vai para um branch novo,
`coop-kit`; nada é commitado. Se o repositório está no GitHub, a parte do
GitHub roda também; ela pergunta antes de proteger a `main`, porque daí
em diante a `main` só muda por pull request.

Depois abra o agente no projeto e diga "adote o kit neste projeto". Ele lê
o seu código e o README como briefing, escreve os objetivos, as decisões,
o inventário e o roteiro a partir do que existe, junta os arquivos que o
instalador manteve com os do kit, faz as verificações passarem no seu
código e abre um pull request.

## Só a parte do GitHub

Para um projeto feito de outro jeito, para um instalado na nuvem ou com
o `gh` sem login, ou para trocar o token quando ele vencer (cerca de um
ano):

```sh
install.sh github                       # no projeto: o que estiver faltando
scripts/setup-github.sh --replace-token # num projeto do kit: um token novo
```

O que ele configura no repositório:

- O segredo `CLAUDE_CODE_OAUTH_TOKEN`. O token vai do seu terminal para o
  `gh secret set` por um pipe: nunca para um arquivo, nunca numa linha de
  comando. Um segredo que já existe é mantido, a não ser com
  `--replace-token`.
- O ruleset `coop-kit: main` no branch padrão: as mudanças chegam por
  pull request; as verificações `Review` e as do `checks.yml` precisam
  passar; uma mudança em `.github/` ou no script da revisão espera pelo
  responsável (Code Owners), que é você. Nenhuma aprovação mínima é exigida, porque uma conta
  pessoal não consegue aprovar o próprio pull request; quando uma mudança
  espera por você como Code Owner, você faz o merge com o bypass, que só
  funciona por pull request, nunca com um push direto.

O GitHub Free não tem rulesets para repositórios privados. Nesse caso o
script avisa e segue: a revisão continua comentando em cada pull request,
mas não consegue impedir um merge. Torne o repositório público, ou passe
para o GitHub Pro, e rode de novo.

## A parte do GitLab

O GitLab e o Gitea foram conferidos com imitações das APIs deles, ainda
não num servidor de verdade ([docs/parity.md](docs/parity.md)). Se algo
não funcionar como esta seção diz, [abra uma issue](https://github.com/brahm/project-kit-co-op/issues): o que você
rodou e o que apareceu.

No GitLab, o `.gitlab-ci.yml` roda as mesmas verificações, o acordo, a
revisão automática e o painel. Na raiz do projeto, com o `glab` logado
como maintainer:

```sh
coop-kit gitlab                                   # o token da CI, o da revisão, a main protegida
scripts/setup-gitlab.sh --ci-project GRUPO/NOME   # um time: o arquivo da CI à parte
```

Ele salva o token da CI (um project access token onde o plano tem, ou
um que você cola) e o da revisão como variáveis mascaradas dos jobs que
rodam os scripts do branch de destino, protege a `main` e agenda o
painel. Um merge request roda o próprio arquivo da CI, que poderia ler
essas variáveis, a não ser que o arquivo fique num projeto que só o
líder muda: num time, deixe lá. No Free, o GitLab não exige aprovação e
o job `Agreement` segura o merge. Os
detalhes estão em `docs/kit.md`, "GitLab".

## A parte do Gitea

No Gitea, o `.gitea/workflows` roda as mesmas verificações, o acordo, a
revisão e o painel (como artefato: o Gitea não tem Pages). Ponha
`service = "gitea"` no `docs/team.toml`, ligue o Actions no repositório
e, na raiz do projeto, como admin:

```sh
GITEA_TOKEN=... coop-kit gitea     # ou digitado quando pedir; GITEA_URL se o servidor não é o host do remoto
```

Ele salva o segredo da revisão e protege a `main` com as verificações
`Checks`, `Agreement` e `Review`, e num time uma aprovação. Os detalhes
estão em `docs/kit.md`, "Gitea".

## Um time

O líder acrescenta cada pessoa, num pull request, e cada pessoa prepara
a própria máquina:

```sh
coop-kit member add LOGIN     # o líder, no projeto: docs/team.toml e CODEOWNERS
coop-kit join                 # o novo membro, no clone dele, depois do merge
```

O `member` também aceita `remove`, `leader` (outro membro passa a
liderar) e `payer` (de quem é a conta que paga a revisão automática).
Quando o time passa de um para dois, ele pergunta de quem é a conta que
paga a revisão, o que pede o acordo de todos. Depois do merge desse pull
request, o `coop-kit github` protege a `main` para o time: a aprovação
de outra pessoa e code owners com um segundo dono (D-049). O `join` confere que você está no
`docs/team.toml`, instala o driver de merge dos registros no seu clone e
oferece as regras para o seu usuário; não muda arquivo do projeto. Quem
paga a revisão salva o segredo dela com `coop-kit github`.

O [Manual do time](https://brahm.github.io/project-kit-co-op/manual/time/)
acompanha um time de quatro pessoas num projeto de exemplo, do primeiro
colaborador à passagem de um item em andamento.

## As suas regras para todos os projetos

```sh
install.sh user
```

Acrescenta as regras de trabalho do kit em `~/.claude/CLAUDE.md`,
`~/.codex/AGENTS.md` e `~/.pi/agent/AGENTS.md` (entre linhas marcadoras),
copia as skills, e pergunta uma única vez os seus padrões para projetos
novos: nome, idiomas, fuso horário, licença e conta do GitHub. O
`install.sh new` e o `existing` usam esses padrões, e assim perguntam
menos. Ele nunca sobrescreve um arquivo seu; edite os padrões onde ele os
gravou. `install.sh user --help` lista as opções. O OpenCode lê os
arquivos do Claude Code enquanto não tem um `~/.config/opencode/AGENTS.md`
próprio; com um, `install.sh user --tools opencode` acrescenta as regras
lá também.

## Atualizar

Atualizar é opcional. Um projeto feito com o kit continua funcionando
como está, e cresce a partir de onde começou. Atualize quando uma versão
mais nova do kit trouxer algo que o time queira.

```sh
install.sh update                       # num projeto, ou: install.sh update caminho/do/projeto
```

O `coop-kit` sem nenhum comando, num projeto que já tem o kit, faz o
mesmo.

1. Atualiza a sua cópia do kit (`git pull` em `~/.coop-kit`, ou na sua
   cópia).
2. Se o kit está instalado para todos os seus projetos, troca as regras e as
   skills dele pela versão nova, mantendo os seus padrões.
3. Num projeto, compara a versão do kit dele (`docs/kit.md`) com a mais
   nova e diz o que fazer.

O projeto em si é atualizado pelo agente dele, quando a equipe escolher:
diga "atualize o kit". Ele lê o `HISTORY.md` do kit a partir da versão do
projeto e junta o kit novo aos arquivos do projeto com
`scripts/update-kit.py`, mantendo o que foi ajustado ao projeto, as
verificações da linguagem dele e as regras próprias (a skill
`update-from-template`). Onde o kit e o projeto mudaram as mesmas linhas,
ele mostra os dois lados para você escolher. Depois roda as verificações
e abre um pull request só com a atualização.

## Do Project Kit original

```sh
coop-kit migrate                        # no projeto, ou: coop-kit migrate caminho/do/projeto
```

1. Para se o projeto não tem o Project Kit original (o `docs/kit.md`
   dele nomeia aquele template) ou tem mudanças não commitadas.
2. Cria a branch `kit/migrate`: o histórico fica, e a mudança chega como
   um pull request.
3. Troca os arquivos que vêm do kit (as regras, as skills, `scripts/`,
   os workflows, os hooks dos agentes) pelos do Co-op, acrescenta os
   novos, como o `docs/team.toml`, e lista cada um.
4. Converte os registros para os formatos do Co-op
   (`scripts/records.py migrate`). O time tem uma pessoa até você
   acrescentar as outras (`coop-kit member add`).

Depois diga ao agente do projeto "termine a migração para o kit Co-op":
ele traz de volta o que o kit original tinha ajustado ao projeto, a
partir do `git diff main -- ARQUIVO`, roda as verificações e abre o pull
request.

## Começar pelo "Use this template" do GitHub

Se você prefere o botão, crie uma vez um repositório só com a pasta do
modelo:

```sh
cp -R coop-kit/project-template meu-modelo && cd meu-modelo
git init -b main && git add -A && git commit -m "Agent project template"
gh repo create meu-modelo --private --source . --push
```

e marque "Template repository" nas configurações dele. Um projeto criado
pelo botão é preenchido pelo agente quando você o abre pela primeira vez;
rode `scripts/setup-github.sh` nele para ligar a revisão. Não use o botão
no próprio repositório do kit: isso copia o kit inteiro.
