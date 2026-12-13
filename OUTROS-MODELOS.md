# Usar o kit com outros modelos

(English: [OTHER-MODELS.md](OTHER-MODELS.md).)

O kit foi feito para um plano Claude Pro ou Max, e esse continua sendo o
jeito que roda tudo dele. Ele também funciona com outros modelos: o
OpenRouter, as APIs de fornecedores chineses (DeepSeek, GLM da Z.ai, Kimi
da Moonshot, MiniMax, Qwen) e um modelo servido no seu próprio computador
(Ollama, LM Studio, llama.cpp). Quanto do kit roda depende do agente, não
do modelo: as regras, as skills e as verificações são arquivos e scripts,
e os hooks são do agente. Esta página mostra cada caminho e o que cada um
deixa de fora.

Os [Guias](https://brahm.github.io/project-kit-co-op/guias/#other-models)
têm os mesmos passos, com os comandos para copiar e ilustrações de cada
tela.

## O Claude Code primeiro

O kit é desenvolvido, testado e documentado primeiro no Claude Code. É o
único agente em que o kit roda inteiro ([abaixo](#o-que-cada-caso-deixa-de-fora)).
Os outros agentes continuam atendidos, e a tabela abaixo diz em que caso
cada um serve. Num time cada pessoa escolhe o seu agente, e as garantias
da `main` ficam as mesmas para todos.

## Como os agentes se saíram

O Project Kit original mede os seus agentes com uma avaliação de tarefas,
no mesmo modelo e em vários; a página dele
[Usar o kit com outros modelos](https://github.com/brahm/project-kit/blob/main/OUTROS-MODELOS.md)
traz as rodadas. O kit 2.0 dele e este compartilham as regras, as
verificações e os hooks que essas rodadas testaram, mas não todos os
arquivos, então os números de lá servem de guia aqui, não de medida. Nas
rodadas dele o Claude Code manteve as decisões do dono em todos os
modelos, e o Codex passou em todas as tarefas num plano do ChatGPT. O
OpenCode e o Pi passaram a mantê-las quando o estado começou a listar as
decisões em vigor e o plugin do OpenCode passou a rodar no OpenCode 2, o
que este kit agora também faz.

| O seu caso | O agente |
| --- | --- |
| Um plano Claude Pro ou Max | O Claude Code nele |
| Outro fornecedor ou um modelo gratuito, e as decisões do projeto importam | O Claude Code apontado para ele |
| Um plano do ChatGPT | O Codex nele |
| Um agente aberto para qualquer fornecedor | O OpenCode ou o Pi, com o plugin ou a extensão do kit, que lhes dão as decisões em vigor no início |

## Qual caminho escolher

| Você quer | O caminho | O que do kit roda |
| --- | --- | --- |
| O kit inteiro, nos modelos de outro fornecedor | [Claude Code apontado para outro fornecedor](#claude-code-em-outro-fornecedor) | Tudo: as regras, as skills, todos os hooks, a trava antes do pull request, o registro de cada sessão |
| O kit inteiro, num modelo do seu computador | [Claude Code num modelo local](#claude-code-num-modelo-local) | Tudo, até onde o modelo consegue seguir as skills |
| Um agente aberto, feito para qualquer fornecedor | [Pi](#pi) ou [OpenCode](#opencode) | As regras, as skills, o estado no início e a trava, pela extensão ou pelo plugin do kit; sem o registro das sessões |
| O Codex, num modelo local | [Codex com Ollama](#codex-num-modelo-local) | Tudo o que o Codex roda no seu plano do ChatGPT |

Seja qual for o caminho, três coisas não mudam:

- **A revisão automática no CI roda no Claude**, com o token de um plano
  do Claude (`claude setup-token`). Sem o token, o GitHub pula a revisão
  com um aviso e a verificação passa; a revisão que o agente faz antes de
  cada pull request, e a trava que espera por ela, continuam valendo.
- A revisão cruzada usa os planos do próprio Claude e do Codex.
  Quando o agente roda em outro fornecedor, a revisão cruzada pede a
  segunda opinião ao Claude (no seu plano do Claude) ou ao Codex (no seu
  plano do ChatGPT), nunca ao fornecedor para o qual o agente aponta, e
  deixa as chaves desse fornecedor fora do ambiente de quem revisa.
- Cada fornecedor vê o código em que trabalha. Um modelo no seu
  computador é o único caminho em que o código não sai dele.

## O que cada caso deixa de fora

O que impede uma mudança com verificações vermelhas de chegar à main não
depende do agente. Depende do serviço do repositório e da proteção que o
`scripts/setup-github.sh`, o `setup-gitlab.sh` ou o `setup-gitea.sh`
grava: a garantia mora no CI e nas regras do serviço, nunca no agente.
Onde elas valem, o servidor recusa o merge, faça o agente o que fizer.
Num repositório privado do GitHub Free, nada no servidor impede, e sobram
a trava do agente e o relatório de estado. O agente muda o que acontece
antes disso, na sessão:

| | Claude Code, plano do Claude | Claude Code, outro fornecedor | Claude Code, modelo local | Pi | OpenCode |
| --- | --- | --- | --- | --- | --- |
| Regras (`AGENTS.md`) e skills | Sim | Sim | Sim | Sim | Sim |
| As garantias do serviço (o CI, as regras da main, o acordo do time) | Sim | Sim | Sim | Sim | Sim |
| Estado no início da sessão | Sim | Sim | Sim | Sim, depois que você confia no projeto | Sim; no OpenCode 1, por um hook experimental |
| Trava: nenhum pull request sem revisão de código | Sim | Sim | Sim | Sim, depois que você confia no projeto | Sim |
| Registro de cada sessão no painel | Sim | Sim | Sim | Não | Não |
| Subagentes (a checagem separada de um achado de segurança) | Sim | Sim, no mesmo fornecedor | Sim, no mesmo modelo | Não: o próprio agente checa de novo | Sim |
| Quanto custa | Seu plano | O plano ou os tokens do fornecedor | Seu computador | Do fornecedor | Do fornecedor |
| Quão bem as skills são seguidas | Como foram desenhadas | Depende do modelo | Depende do modelo e do contexto dele | Depende do modelo | Depende do modelo |

As skills são procedimentos longos, de vários passos, escritos para
modelos que usam ferramentas bem. Um modelo mais fraco nisso pode pular
passos, parar antes ou não conseguir editar arquivos. As verificações do
kit (`scripts/check-all.sh`, a trava e o CI) pegam parte disso; elas não
deixam o modelo melhor.

## Claude Code em outro fornecedor

O Claude Code conversa com qualquer servidor que fale a API da Anthropic.
Vários fornecedores têm um, e a sua própria documentação:

| Fornecedor | `ANTHROPIC_BASE_URL` | Chave | Plano | Documentação dele |
| --- | --- | --- | --- | --- |
| OpenRouter | `https://openrouter.ai/api` | `ANTHROPIC_AUTH_TOKEN` | Tokens | [Claude Code integration](https://openrouter.ai/docs/cookbook/coding-agents/claude-code-integration) |
| DeepSeek | `https://api.deepseek.com/anthropic` | `ANTHROPIC_AUTH_TOKEN` | Tokens | [Integrate with Claude Code](https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code) |
| Z.ai (GLM) | `https://api.z.ai/api/anthropic` | `ANTHROPIC_AUTH_TOKEN` | GLM Coding Plan (mensal) | [Claude Code](https://docs.z.ai/devpack/tool/claude) |
| Kimi | `https://api.kimi.ai/coding/` | `ANTHROPIC_API_KEY` | Assinatura Kimi Code | [Claude Code](https://www.kimi.com/code/docs/en/third-party-tools/claude-code.html) |
| MiniMax | `https://api.minimax.io/anthropic` | `ANTHROPIC_AUTH_TOKEN` | M Plan | [Claude Code](https://platform.minimax.io/docs/token-plan/claude-code) |

Cada uma também diz quais modelos configurar (`ANTHROPIC_MODEL` e as
variáveis `ANTHROPIC_DEFAULT_*_MODEL`); pegue-os de lá, porque mudam com
frequência. O Claude Code só aceita um modelo de outro fornecedor no lugar
de um nome dele: `--model qwen/...` sozinho para em "Not logged in".
Aponte `ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL` e
`CLAUDE_CODE_SUBAGENT_MODEL` para ele e escolha `sonnet`, para nenhuma
chamada ir para outro modelo, pago inclusive.

Mantenha o seu plano do Claude nos outros projetos: configure as
variáveis para um projeto, não para o computador todo. Nesse projeto,
escreva-as em `.claude/settings.local.json`, que o kit deixa fora do git:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.deepseek.com/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "sua chave do DeepSeek",
    "ANTHROPIC_MODEL": "o modelo que a documentação dele indica"
  }
}
```

ou abra o Claude Code com elas, para uma sessão:

```sh
ANTHROPIC_BASE_URL=https://openrouter.ai/api ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY" ANTHROPIC_API_KEY= claude
```

O `/status` do Claude Code mostra qual servidor e qual token ele usa, e o
`coop-kit detect` diz isso numa linha `Models:`. Depois, instale o kit
como sempre.

O que fica de fora:

- O Claude Code é feito para os modelos do Claude. O OpenRouter diz que
  só garante o Claude Code com os modelos da Anthropic; os outros
  fornecedores testam os próprios modelos com ele.
- O que você paga é do fornecedor: os limites do plano dele, ou cada
  token. OpenRouter e DeepSeek cobram por token; Z.ai, Kimi e MiniMax
  vendem planos mensais de programação.
- O OpenRouter também tem modelos gratuitos, com nome terminado em
  `:free` (`opencode models | grep ':free'` lista). Eles aceitam 20
  pedidos por minuto, e 50 por dia até a conta comprar 10 dólares de
  crédito uma vez; depois, 1.000 por dia ([OpenRouter](https://openrouter.ai/collections/free-models)).
  Uma tarefa de um agente faz dezenas de pedidos, então 50 por dia dão
  poucas tarefas.
- A revisão automática no CI continua pedindo um token do Claude; sem
  ele, é pulada.

## Claude Code num modelo local

Três servidores rodam um modelo no seu computador e falam a API da
Anthropic, então o Claude Code conversa com eles como conversa com o
Claude: o [Ollama](https://ollama.com), o [LM Studio](https://lmstudio.ai)
e o [llama.cpp](https://github.com/ggml-org/llama.cpp). Qualquer que seja
a escolha, carregue um modelo que use ferramentas, com contexto de 64 mil
tokens ou mais.

| Servidor | `ANTHROPIC_BASE_URL` | `ANTHROPIC_AUTH_TOKEN` | Contexto | A documentação dele |
| --- | --- | --- | --- | --- |
| Ollama | `http://localhost:11434` | `ollama` | `OLLAMA_CONTEXT_LENGTH=64000 ollama serve`, ou o controle no app | [Claude Code](https://docs.ollama.com/integrations/claude-code), [API da Anthropic](https://docs.ollama.com/api/anthropic-compatibility) |
| LM Studio | `http://localhost:1234` | `lmstudio` | Ao carregar o modelo | [Claude Code](https://lmstudio.ai/docs/integrations/claude-code) |
| llama.cpp | `http://127.0.0.1:8080` | qualquer palavra | `-c 65536` | [Anúncio](https://huggingface.co/blog/ggml-org/anthropic-messages-api-in-llamacpp) |

Em todos, `ANTHROPIC_API_KEY` fica vazia, para que o Claude Code não
mande a sua chave do Claude ao servidor local.

No Ollama, baixe um modelo e abra o Claude Code nele; o `ollama launch
claude` define as variáveis só para aquela sessão:

```sh
ollama pull qwen3.5
ollama launch claude
```

ou à mão:

```sh
ANTHROPIC_BASE_URL=http://localhost:11434 ANTHROPIC_AUTH_TOKEN=ollama ANTHROPIC_API_KEY= claude --model qwen3.5
```

No LM Studio, carregue o modelo, ligue o servidor (em Developer no app,
ou com o `lms`) e aponte o Claude Code para ele:

```sh
lms server start --port 1234
ANTHROPIC_BASE_URL=http://localhost:1234 ANTHROPIC_AUTH_TOKEN=lmstudio ANTHROPIC_API_KEY= claude --model o-modelo-que-voce-carregou
```

No llama.cpp, o `llama-server` baixa o modelo e atende na porta 8080:

```sh
llama-server -hf unsloth/Qwen3-Next-80B-A3B-Instruct-GGUF:Q4_K_M -c 65536
ANTHROPIC_BASE_URL=http://127.0.0.1:8080 ANTHROPIC_AUTH_TOKEN=local ANTHROPIC_API_KEY= claude
```

Se o Claude Code recusar o nome do modelo, passe-o como na seção
anterior, em `ANTHROPIC_DEFAULT_SONNET_MODEL`,
`ANTHROPIC_DEFAULT_HAIKU_MODEL` e `CLAUDE_CODE_SUBAGENT_MODEL`, e escolha
`sonnet`.

O que fica de fora:

- **O modelo precisa de um contexto de pelo menos 64 mil tokens** e de
  usar ferramentas; a documentação do Ollama pede as duas coisas. As
  regras, uma skill e os arquivos de uma tarefa ocupam boa parte disso. O
  Ollama pode dar menos se você não definir; o `ollama ps` mostra, na
  coluna CONTEXT.
- O hardware dita o ritmo. Um modelo pequeno o bastante para um
  notebook é lento em tarefas longas e mais fraco em procedimentos de
  vários passos; o kit funciona melhor com o maior modelo que o seu
  computador aguenta.
- Os subagentes rodam no mesmo modelo local, então a checagem separada
  de um achado de segurança é uma segunda passada do mesmo modelo.
- A revisão automática no CI continua pedindo um token do Claude.

Em troca, o código nunca sai do seu computador, e nada é cobrado.

## Pi

O [Pi](https://pi.dev) funciona com muitos fornecedores por chave de API
(OpenRouter, DeepSeek, Kimi, Z.ai, MiniMax, entre outros), com os planos
do ChatGPT, do Copilot e do Kimi Code pelo `/login` (os do Claude não), e com qualquer servidor
que fale a API da OpenAI, da Anthropic ou do Google, inclusive os locais,
declarados em `~/.pi/agent/models.json`
([documentação dele](https://github.com/earendil-works/pi/tree/main/packages/coding-agent/docs/models.md)).
Para um modelo local, `ollama launch pi` faz tudo
([documentação do Ollama](https://docs.ollama.com/integrations/pi)).

O kit dá ao Pi:

- O `AGENTS.md`, que o Pi lê sozinho, e as skills em `.pi/skills`.
- `.pi/extensions/project-kit.js`, que dá ao agente o estado do projeto
  no início da sessão e recusa um pull request cuja mudança não tem
  revisão de código registrada. O Pi só carrega as skills e as extensões
  de um projeto depois que você confia nele, o que ele pergunta na
  primeira vez (ou abra-o uma vez com `pi --approve`).
- O hook `pre-push` do git, que avisa de uma mudança sem revisão.

O que fica de fora: o registro de cada sessão no painel, e os
subagentes (o Pi não tem; o próprio agente checa de novo um achado de
segurança).

## OpenCode

O [OpenCode](https://opencode.ai) tem mais de 75 fornecedores no
`/connect`, entre eles OpenRouter, DeepSeek, Moonshot (Kimi), Z.ai com o
Coding Plan e MiniMax, e qualquer servidor que fale a API da OpenAI,
inclusive os locais, declarados no `opencode.json`
([documentação dele](https://opencode.ai/docs/providers)). Para um modelo local,
`ollama launch opencode` faz tudo
([documentação do Ollama](https://docs.ollama.com/integrations/opencode)).
A partir do OpenCode 2, o `opencode run` fala com um servidor; passe
`--standalone` para ele rodar o próprio, que lê a chave do fornecedor do
seu terminal.

O kit dá ao OpenCode:

- O `AGENTS.md` e as skills em `.claude/skills`, que o OpenCode lê
  sozinho.
- `.opencode/plugins/project-kit.js`, que põe o estado do projeto no
  prompt de sistema de cada chamada ao modelo e recusa um pull request
  cuja mudança não tem revisão de código registrada. Ele roda no
  OpenCode 2, pela API de plugins dele, e no OpenCode 1 a partir da
  1.18.29, onde o estado usa um hook que o OpenCode marca como
  experimental. Se uma versão tirar esse hook, o agente roda
  `python3 scripts/status.py` pela regra 4 do `AGENTS.md`, como todo
  agente sem hooks.
- O hook `pre-push` do git.

O que fica de fora: o registro de cada sessão no painel. Quem usa modelos
locais pequenos com o OpenCode relata que a edição de arquivos falha
([um exemplo](https://dev.to/jovan_chan_9500711396d4e6/opencode-ollama-in-2026-the-setup-that-works-and-the-file-write-bug-you-need-to-know-about-5bi8));
tente um modelo maior antes de culpar o kit.

## Codex num modelo local

O Codex roda num modelo local com `ollama launch codex`, ou
`codex --oss` ([documentação do Ollama](https://docs.ollama.com/integrations/codex)).
Os hooks do kit para o Codex (`.codex/hooks.json`) rodam como no seu plano
do ChatGPT. A revisão cruzada continua pedindo ao Codex no seu plano do
ChatGPT, nunca ao modelo local, quando o agente é o Claude Code.

## O instalador

Nada a escolher: `--tools all`, o padrão, prepara o kit para todos os
agentes, inclusive a extensão do Pi e o plugin do OpenCode. `--tools` com
uma lista deixa os outros de fora (`--tools claude,opencode`). O
`coop-kit detect` diz numa linha `Models:` quando o Claude Code aponta
para outro fornecedor ou para o seu computador, e
`install.sh user --tools opencode` instala as suas regras para o OpenCode
(com as do Claude Code instaladas, o OpenCode já as lê).
