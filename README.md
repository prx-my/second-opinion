<img src="assets/banner.png" alt="A satisfied doctor walks out while a second doctor spots a red fracture in an X-ray of computer code.">

# second-opinion

Ask the other AI before you ship.

https://github.com/user-attachments/assets/93b75282-8f12-49cd-bfff-2528a9e77869

20 seconds, with sound. Fast cuts and some flashing.

This is a free skill for Claude Code and Codex. Tell the one you're using to ask the other, the way you'd say it to a person:

> Ask Sol whether this migration plan is safe.

> Ask Opus if there's a simpler way to do this.

The other model reads the same files, without being able to change them, and answers. You get its answer, then where your own agent agrees and where it doesn't.

## It caught a bug in itself

Claude wrote this skill, and all 15 of its tests passed. Before sharing it, Claude used it to ask Sol one question: does the code do what the README promises?

Sol came back with this, among other things:

> The prescribed heredoc prevents Codex's shell parser from matching the installed prefix. Users can still hit approval failures after installing.

In plain words: asking Claude from Codex, half of what this skill is for, could get blocked. Claude ran it to check, and it was blocked. That is fixed now.

They didn't agree on everything. Sol also wanted Codex to ask your permission before every question. Claude kept the one-time rule that `install.sh` adds, because you've already asked for the second opinion by then. The rule is explained under [What it can touch](#what-it-can-touch).

## Install

You need [Claude Code](https://code.claude.com) and [Codex](https://github.com/openai/codex), both up to date and signed in.

```bash
git clone https://github.com/prx-my/second-opinion
bash second-opinion/install.sh
```

Start a new session in either one and say "Ask Sol what it thinks of this plan" from Claude Code, or "Ask Opus what it thinks of this plan" from Codex.

Keep the cloned folder, because the install links to it. To update, run `git pull` in it. On Windows, use Git Bash, and run `install.sh` again after each update.

There are no API keys. Questions run on the accounts you're already signed in to, and count toward their usage limits or billing.

## Who you can ask

| Say | You get |
|---|---|
| ChatGPT, GPT, Codex or OpenAI | Codex, with its default model |
| Sol, Astra, Terra or Luna | the newest OpenAI model with that name |
| a full name, like `gpt-6.2-sol` | exactly that model |
| Claude or Anthropic | Claude Code, with its default model |
| Opus, Sonnet, Haiku or Fable | that Claude model |

OpenAI names come from the list Codex keeps of the models it can use, so new ones work without updating the skill.

## What it can touch

**Your files stay as they are.** Claude gets tools to read, search and look things up on the web, and nothing else, whatever your own settings allow. Codex runs in its read-only sandbox.

**What it reads leaves your computer.** The question, and every file the other model opens, goes to OpenAI or Anthropic. The skill tells your agent to share only the files that matter and to leave out secrets and personal details. That is an instruction, not a lock, so don't use it in a folder whose contents you can't share.

**One script is let out of Codex's sandbox.** Codex can't reach Claude's sign-in from inside its sandbox, so `install.sh` adds a rule that lets the `ask` script, and nothing else, run outside it without asking you each time. The rule trusts whatever is in that file, including after a `git pull`. It is saved in `~/.codex/rules/second-opinion.rules`.

**It asks once.** A model giving a second opinion can't use this skill to ask for a third.

## Good to know

- Every question starts fresh. The other model remembers nothing from the last one.
- A careful answer can take a few minutes.
- In the Claude desktop app, asking for another Claude model uses a subagent, because the app's sign-in isn't available to scripts.
- MCP servers you've added to Codex still load when Codex is asked, and the sandbox doesn't cover them.
- It's tested on macOS, and the offline tests also pass on Linux. Nobody has tried it on Windows yet, so [reports are welcome](https://github.com/prx-my/second-opinion/issues).

## Use it from a terminal

```bash
bash ask sol "Is there a race condition in worker.py?"
bash ask opus - < question.txt
```

`bash test.sh` runs the tests. They use stand-ins for both tools, so they need no sign-in and no network.

## Uninstall

```bash
rm ~/.claude/skills/second-opinion ~/.codex/skills/second-opinion
rm ~/.codex/rules/second-opinion.rules
```

Then delete the cloned folder. On Windows the first two are copied folders, so delete those instead.

[MIT license](LICENSE)
