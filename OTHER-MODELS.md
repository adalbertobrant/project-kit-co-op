# Using the kit with other models

(Português: [OUTROS-MODELOS.md](OUTROS-MODELOS.md).)

The kit is made for a Claude Pro or Max plan, and that remains the way
that runs all of it. It also works with other models: OpenRouter, the
APIs of Chinese providers (DeepSeek, Z.ai's GLM, Moonshot's Kimi,
MiniMax, Qwen), and a model served on your own computer (Ollama,
LM Studio, llama.cpp). How much of the kit runs then depends on the
agent, not on the model: the rules, the skills and the checks are files
and scripts, and the hooks are the agent's. This page shows each way, and
what each one leaves out.

The [Guides](https://brahm.github.io/project-kit-co-op/en/guides/#other-models)
have the same steps, with the commands to copy and pictures of each
screen.

## Claude Code first

The kit is developed, tested and documented in Claude Code first. It is
the only agent in which all of the kit runs ([below](#what-each-case-leaves-out)).
The other agents are served, and the table below says when each one
fits. In a team each person picks their own agent, and the guarantees of
`main` stay the same for all of them.

## How the agents did

The original Project Kit measures its agents with an evaluation of tasks,
on the same model and on several; its page
[Using the kit with other models](https://github.com/brahm/project-kit/blob/main/OTHER-MODELS.md)
gives the rounds. Its kit 2.0 and this one share the rules, the checks
and the hooks those rounds tested, but not every file, so its numbers are
a guide here, not a measure. In its rounds Claude Code kept the decisions
of the owner on every model, and Codex passed every task on a ChatGPT
plan. OpenCode and Pi kept them once the state listed the decisions in
force and the OpenCode plugin ran in OpenCode 2, which this kit also
does now.

| Your case | The agent |
| --- | --- |
| A Claude Pro or Max plan | Claude Code on it |
| Another provider or a free model, and the project's decisions matter | Claude Code pointed to it |
| A ChatGPT plan | Codex on it |
| An open agent for any provider | OpenCode or Pi, with the kit's plugin or extension, which give them the decisions in force at the start |

## Which way to choose

| You want | The way | What of the kit runs |
| --- | --- | --- |
| All of the kit, on another provider's models | [Claude Code pointed to another provider](#claude-code-on-another-provider) | All of it: the rules, the skills, every hook, the gate before a pull request, the record of each session |
| All of the kit, on a model on your computer | [Claude Code on a local model](#claude-code-on-a-local-model) | All of it, as far as the model can follow the skills |
| An open agent made for any provider | [Pi](#pi) or [OpenCode](#opencode) | The rules, the skills, the state at the start and the gate, by the kit's extension or plugin; no record of the sessions |
| Codex, on a local model | [Codex with Ollama](#codex-on-a-local-model) | All that Codex runs on your ChatGPT plan |

Whatever the way, three things stay as they are:

- **The automatic review in CI runs on Claude**, with the token of a
  Claude plan (`claude setup-token`). Without the token, GitHub skips it
  with a notice and the check passes; the review that the agent does
  before each pull request, and the gate that waits for it, still run.
- The cross review uses Claude's and Codex's own plans. When the
  agent runs on another provider, the cross review asks Claude (on your
  Claude plan) or Codex (on your ChatGPT plan) for the second opinion,
  never the provider the agent is pointed to, and it leaves that
  provider's keys out of the reviewer's environment.
- Each provider sees the code it works on. A model on your computer
  is the only way in which the code stays there.

## What each case leaves out

What stops a change with red checks from reaching main does not depend
on the agent. It depends on the service of the repository and on its
protection, which `scripts/setup-github.sh`, `setup-gitlab.sh` or
`setup-gitea.sh` writes: the guarantee lives in the CI and in the rules
of the service, never in the agent. Where they hold, the server
refuses the merge whatever the agent did. On a private repository of
GitHub Free, nothing on the server stops it, and the agent's gate and
the state report are what is left. The agent changes what happens before
that, in the session:

| | Claude Code, Claude plan | Claude Code, another provider | Claude Code, local model | Pi | OpenCode |
| --- | --- | --- | --- | --- | --- |
| Rules (`AGENTS.md`) and skills | Yes | Yes | Yes | Yes | Yes |
| The guarantees of the service (the CI, the rules of main, the agreement of the team) | Yes | Yes | Yes | Yes | Yes |
| State when a session starts | Yes | Yes | Yes | Yes, once the project is trusted | Yes; in OpenCode 1, by an experimental hook |
| Gate: no pull request without a code review | Yes | Yes | Yes | Yes, once the project is trusted | Yes |
| Record of each session in the dashboard | Yes | Yes | Yes | No | No |
| Subagents (the separate check of a security finding) | Yes | Yes, on the same provider | Yes, on the same model | No: the agent checks it again itself | Yes |
| What it costs | Your plan | That provider's plan or tokens | Your computer | That provider's | That provider's |
| How well the skills are followed | As designed | Depends on the model | Depends on the model and its context | Depends on the model | Depends on the model |

The skills are long, multi-step procedures, written for models that call
tools well. A model that is weaker at that may skip steps, stop early or
fail to edit files. The kit's checks (`scripts/check-all.sh`, the gate and
the CI) catch part of it; they do not make the model better.

## Claude Code on another provider

Claude Code talks to any server that speaks Anthropic's API. Several
providers have one, and their own documentation:

| Provider | `ANTHROPIC_BASE_URL` | Key | Plan | Its documentation |
| --- | --- | --- | --- | --- |
| OpenRouter | `https://openrouter.ai/api` | `ANTHROPIC_AUTH_TOKEN` | Tokens | [Claude Code integration](https://openrouter.ai/docs/cookbook/coding-agents/claude-code-integration) |
| DeepSeek | `https://api.deepseek.com/anthropic` | `ANTHROPIC_AUTH_TOKEN` | Tokens | [Integrate with Claude Code](https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code) |
| Z.ai (GLM) | `https://api.z.ai/api/anthropic` | `ANTHROPIC_AUTH_TOKEN` | GLM Coding Plan (monthly) | [Claude Code](https://docs.z.ai/devpack/tool/claude) |
| Kimi | `https://api.kimi.ai/coding/` | `ANTHROPIC_API_KEY` | Kimi Code membership | [Claude Code](https://www.kimi.com/code/docs/en/third-party-tools/claude-code.html) |
| MiniMax | `https://api.minimax.io/anthropic` | `ANTHROPIC_AUTH_TOKEN` | M Plan | [Claude Code](https://platform.minimax.io/docs/token-plan/claude-code) |

Each one also names the models to set (`ANTHROPIC_MODEL` and the
`ANTHROPIC_DEFAULT_*_MODEL` variables); take them from there, because
they change often. Claude Code takes a model of another provider only under
one of its own names: `--model qwen/...` alone stops at "Not logged in".
Set `ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL` and
`CLAUDE_CODE_SUBAGENT_MODEL` to it and choose `sonnet`, so that no call
goes to another model, a paid one included.

Keep your Claude plan for your other projects: set the variables for one
project, not for the whole computer. In that project, write them in
`.claude/settings.local.json`, which the kit keeps out of git:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.deepseek.com/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "your DeepSeek key",
    "ANTHROPIC_MODEL": "the model its documentation names"
  }
}
```

or start Claude Code with them, for one session:

```sh
ANTHROPIC_BASE_URL=https://openrouter.ai/api ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY" ANTHROPIC_API_KEY= claude
```

`/status` in Claude Code shows which server and token it uses, and
`coop-kit detect` says it in a line `Models:`. Then install the kit as
usual.

What it leaves out:

- Claude Code is made for Claude's models. OpenRouter says that it
  guarantees Claude Code only with Anthropic's models; the other
  providers test their own models with it.
- What you pay is that provider's: its plan's limits, or each token.
  OpenRouter and DeepSeek bill by token; Z.ai, Kimi and MiniMax sell
  monthly coding plans.
- OpenRouter also has free models, whose names end in `:free`
  (`opencode models | grep ':free'` lists them). They allow 20 requests a
  minute, and 50 a day until the account has bought 10 dollars of credit
  once, then 1,000 a day ([OpenRouter](https://openrouter.ai/collections/free-models)).
  A task of an agent makes tens of requests, so 50 a day is a few tasks.
- The automatic review in CI still needs a Claude token; without one it
  is skipped.

## Claude Code on a local model

Three servers run a model on your computer and speak Anthropic's API, so
Claude Code talks to them as it does to Claude: [Ollama](https://ollama.com),
[LM Studio](https://lmstudio.ai) and [llama.cpp](https://github.com/ggml-org/llama.cpp).
Whichever you choose, load a model that calls tools, with a context of
64,000 tokens or more.

| Server | `ANTHROPIC_BASE_URL` | `ANTHROPIC_AUTH_TOKEN` | Context | Its documentation |
| --- | --- | --- | --- | --- |
| Ollama | `http://localhost:11434` | `ollama` | `OLLAMA_CONTEXT_LENGTH=64000 ollama serve`, or the slider in the app | [Claude Code](https://docs.ollama.com/integrations/claude-code), [Anthropic's API](https://docs.ollama.com/api/anthropic-compatibility) |
| LM Studio | `http://localhost:1234` | `lmstudio` | When you load the model | [Claude Code](https://lmstudio.ai/docs/integrations/claude-code) |
| llama.cpp | `http://127.0.0.1:8080` | any word | `-c 65536` | [Announcement](https://huggingface.co/blog/ggml-org/anthropic-messages-api-in-llamacpp) |

In each, `ANTHROPIC_API_KEY` stays empty, so that Claude Code does not
send your Claude key to the local server.

With Ollama, pull a model and start Claude Code on it; `ollama launch
claude` sets the variables for that session only:

```sh
ollama pull qwen3.5
ollama launch claude
```

or by hand:

```sh
ANTHROPIC_BASE_URL=http://localhost:11434 ANTHROPIC_AUTH_TOKEN=ollama ANTHROPIC_API_KEY= claude --model qwen3.5
```

With LM Studio, load the model, start the server (under Developer in the
app, or with `lms`) and point Claude Code to it:

```sh
lms server start --port 1234
ANTHROPIC_BASE_URL=http://localhost:1234 ANTHROPIC_AUTH_TOKEN=lmstudio ANTHROPIC_API_KEY= claude --model the-model-you-loaded
```

With llama.cpp, `llama-server` downloads the model and listens on port
8080:

```sh
llama-server -hf unsloth/Qwen3-Next-80B-A3B-Instruct-GGUF:Q4_K_M -c 65536
ANTHROPIC_BASE_URL=http://127.0.0.1:8080 ANTHROPIC_AUTH_TOKEN=local ANTHROPIC_API_KEY= claude
```

If Claude Code refuses the model's name, give it as above, through
`ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL` and
`CLAUDE_CODE_SUBAGENT_MODEL`, and choose `sonnet`.

What it leaves out:

- **The model needs a context of at least 64,000 tokens** and must call
  tools; Ollama's documentation asks for both. The rules, a skill and the
  files of a task take a good part of that. Ollama may give less unless you
  set it; `ollama ps` shows it, in the column CONTEXT.
- The hardware sets the pace. A model small enough for a laptop is
  slow on long tasks and weaker at multi-step procedures; the kit works
  best with the largest model your computer can run.
- Subagents run on the same local model, so the separate check of a
  security finding is a second pass of the same model.
- The automatic review in CI still needs a Claude token.

In exchange, the code never leaves your computer, and nothing is billed.

## Pi

[Pi](https://pi.dev) works with many providers by an API key (OpenRouter,
DeepSeek, Kimi, Z.ai, MiniMax, among others), with the ChatGPT, Copilot and
Kimi Code plans by `/login` (not the Claude plans), and with any server that speaks OpenAI's,
Anthropic's or Google's API, local ones included, declared in
`~/.pi/agent/models.json` ([its documentation](https://github.com/earendil-works/pi/tree/main/packages/coding-agent/docs/models.md)).
For a local model, `ollama launch pi` does it all
([Ollama's documentation](https://docs.ollama.com/integrations/pi)).

The kit gives Pi:

- `AGENTS.md`, which Pi reads by itself, and the skills in `.pi/skills`.
- `.pi/extensions/project-kit.js`, which gives the agent the state of the
  project when a session starts and refuses a pull request whose change
  has no code review recorded. Pi loads a project's skills and extensions
  only after you trust the project, which it asks the first time (or
  start it once with `pi --approve`).
- The git `pre-push` hook, which warns of a change without a review.

What it leaves out: the record of each session in the dashboard, and
subagents (Pi has none; the agent checks a security finding again
itself).

## OpenCode

[OpenCode](https://opencode.ai) has more than 75 providers in `/connect`,
among them OpenRouter, DeepSeek, Moonshot (Kimi), Z.ai with its Coding
Plan and MiniMax, and any server that speaks OpenAI's API, local ones
included, declared in `opencode.json`
([its documentation](https://opencode.ai/docs/providers)). For a local model,
`ollama launch opencode` does it all
([Ollama's documentation](https://docs.ollama.com/integrations/opencode)).
From OpenCode 2, `opencode run` talks to a server; give it `--standalone`
to run its own, which reads the provider's key of your shell.

The kit gives OpenCode:

- `AGENTS.md` and the skills in `.claude/skills`, both of which OpenCode
  reads by itself.
- `.opencode/plugins/project-kit.js`, which puts the state of the project
  in the system prompt of each call to the model and refuses a pull
  request whose change has no code review recorded. It runs in OpenCode 2,
  through its plugin API, and in OpenCode 1 from 1.18.29, where the state
  uses a hook that OpenCode marks as experimental. If a version drops
  that hook, the agent runs `python3 scripts/status.py` by rule 4 of
  `AGENTS.md`, as any agent without hooks does.
- The git `pre-push` hook.

What it leaves out: the record of each session in the dashboard. People
who use small local models with OpenCode report that edits to files fail
([an example](https://dev.to/jovan_chan_9500711396d4e6/opencode-ollama-in-2026-the-setup-that-works-and-the-file-write-bug-you-need-to-know-about-5bi8));
try a larger model before you blame the kit.

## Codex on a local model

Codex runs on a local model with `ollama launch codex`, or
`codex --oss` ([Ollama's documentation](https://docs.ollama.com/integrations/codex)).
The kit's hooks for Codex (`.codex/hooks.json`) run as they do on your
ChatGPT plan. The cross review still asks Codex on your ChatGPT plan,
never the local model, when Claude Code is the agent.

## The installer

Nothing to choose: `--tools all`, the default, sets the kit up for every
agent, Pi's extension and OpenCode's plugin included. `--tools` with a
list leaves the others out (`--tools claude,opencode`). `coop-kit detect`
says in a line `Models:` when Claude Code is pointed to another provider
or to your computer, and `install.sh user --tools opencode` installs your
rules for OpenCode (with Claude Code's installed, OpenCode already reads
them).
