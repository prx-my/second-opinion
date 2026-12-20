# second-opinion

**Ask Codex or Claude for a second opinion, from inside the other one.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Works with Claude Code and Codex](https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Codex-8A2BE2)
![macOS and Linux tested, Windows untested](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows%20(untested)-lightgrey)

A skill for **Claude Code** and **Codex** that lets each one ask the other. Say it the way you'd say it to a person:

- *"Ask Sol whether this migration plan is safe."*
- *"Ask ChatGPT to review `src/auth.ts`."*
- *"Ask Opus if there's a simpler way to do this."*

The other model reads the same folder (read-only) and answers. Your agent then shows you that answer next to its own view: where they agree, and where they don't.

## Quick start

```bash
git clone https://github.com/prx-my/second-opinion
bash second-opinion/install.sh
```

Then, in Claude Code or Codex: *"Ask Sol what it thinks of this plan."*

## Why

One model has blind spots that another model often doesn't share. A quick second opinion from a different family catches mistakes before they ship. It runs on the plans you already have (a ChatGPT plan for Codex, a Claude plan for Claude Code), so there are no API keys and no extra cost.

## Names you can use

| You say | It asks |
|---|---|
| ChatGPT, GPT, Codex, OpenAI | Codex, default model |
| Astra, Sol, Terra, Luna... | Codex, the newest model with that name |
| A full model name, like `gpt-6.2-sol` | Codex, that model |
| Claude, Anthropic | Claude Code, default model |
| Opus, Sonnet, Haiku, Fable | Claude Code, that model |

Short OpenAI names are matched against the model list Codex saves after its first run, so new models work without updating this skill.

## Requirements

- At least one of [Claude Code](https://code.claude.com) and [Codex](https://github.com/openai/codex), signed in. You need both to ask in both directions.
- bash. Mac and Linux have it. On Windows, use Git Bash from Git for Windows (Claude Code for Windows needs it too).

## Install

```bash
git clone https://github.com/prx-my/second-opinion
bash second-opinion/install.sh
```

The installer:

1. Links the folder into `~/.claude/skills/second-opinion` and `~/.codex/skills/second-opinion`. Where links aren't allowed (Git Bash without symlink rights), it copies instead.
2. Writes `~/.codex/rules/second-opinion.rules`. This lets this one script run outside Codex's sandbox. Codex needs that to ask Claude, because Claude's sign-in is stored outside the sandbox. No other command gets out.
3. Tells you whether each CLI is signed in, and what to run if it isn't.

Keep the cloned folder: the links point to it. To update, `git pull`. On Windows, run `install.sh` again after pulling (it copied the files).

**Windows:** run `install.sh` from Git Bash. In PowerShell, plain `bash` may start WSL, which has neither CLI, so the skill tells Codex to call Git's `bash.exe` directly.

## Privacy

Asking for a second opinion sends data to the other company:

- The question goes to OpenAI (Codex) or Anthropic (Claude).
- So does every file the other model opens.

The skill tells your agent to point the other model at only the files it needs, and to leave out secrets, keys and personal details unless you ask it to send them. Nothing is logged by this skill. The sign-in checks read only the CLI's exit code and print none of its output (Claude's status includes your email).

## Safety

- **Read-only:** Codex runs with `--sandbox read-only`. Claude runs with `claude -p`, which doesn't allow edits or shell commands unless you have allowed them.
- **No loops:** a model that was asked for a second opinion can't ask a third one. The script sets `ASK_DEPTH` and refuses a nested ask.
- **Sign-in first:** each ask checks the target CLI's sign-in first and stops with the command to run if it's missing.

## Use it directly

```bash
bash ask sol "Is there a race condition in worker.py?"
echo "Long question..." | bash ask opus -
```

## Uninstall

```bash
rm -rf ~/.claude/skills/second-opinion ~/.codex/skills/second-opinion ~/.codex/rules/second-opinion.rules
```

## Tests

```bash
bash test.sh
```

The tests use stand-in versions of both CLIs: no network, no sign-in needed.

## Known limits

- **Windows is untested.** The scripts handle Windows paths and line endings, but nobody has run them on Windows yet. Reports are welcome.
- **Inside the Claude desktop app,** `claude -p` can't use the app's sign-in. When Claude asks a Claude model there, it uses a subagent instead.
- **Each ask starts fresh,** with no memory of earlier asks. Put everything it needs in the question.

## License

MIT. See [LICENSE](LICENSE).
