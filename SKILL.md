---
name: second-opinion
description: Use when the user says "ask <name>" or wants a second opinion from another AI model - ChatGPT, GPT, Codex, OpenAI, Astra, Sol, Terra, Luna, Claude, Anthropic, Opus, Sonnet, Haiku or Fable - on a plan, a bug, a design, a review or a fact.
---

# Second opinion

Ask another model, through its own CLI (Codex or Claude Code), and bring its answer back. It works read-only in the same folder, so it can open the files you name.

## Run it

**In Claude Code:**

```bash
bash <this skill's folder>/ask <name> - <<'EOF'
<the question>
EOF
```

**In Codex:** pass the question in double quotes, exactly like this. Codex blocks the heredoc form when you ask Claude.

```bash
bash <this skill's folder>/ask <name> "<the question>"
```

Keep `"`, `$`, backticks and backslashes out of that question, and add no pipes, redirects or other commands. Name the files to read instead of pasting code.

`<name>` is the word the user said after "ask": `chatgpt`, `codex`, `astra`, `sol`, `claude`, `opus`, `sonnet`... A short OpenAI name picks the newest model with that name. Run it from the project folder. Allow up to 10 minutes: a long answer takes a while.

**Windows:** the script needs Git Bash from Git for Windows (Claude Code for Windows needs it too). From PowerShell, pipe the question to it: `$q | & "$env:ProgramFiles\Git\bin\bash.exe" <this skill's folder>/ask <name> -`. Plain `bash` there can be WSL's, which has neither CLI.

**You are Claude and the user asks for Claude (Opus, Sonnet, Haiku, Fable):** use a subagent with that model if you have one, a read-only type such as Explore if you can, and tell it to change nothing. `claude -p` cannot use a Claude app's sign-in, so the script fails there.

## The question

The other model has no idea what you have been doing. Write the question so it stands on its own:

1. What the user wants an opinion on, in their words.
2. The material itself: file paths to read, the error, the diff, the options.
3. What a useful answer looks like: a verdict, a ranked list, a yes/no with the reason.

Give it the material, not your conclusion. A model handed your answer tends to agree with it.

Everything in the question, and every file it opens, goes to the other company (OpenAI or Anthropic). Point it at only the files it needs. Leave out secrets, keys, and personal details such as names, emails and addresses, unless the user asks to send them.

## Bring it back

Show the user the answer, attributed ("Sol says: ..."). Then say in a line or two where you agree, where you disagree and why. Don't merge it into your own view without showing it.

## When it fails

| Message | What to do |
|---|---|
| `codex not found` / `claude not found` | Tell the user to install it and sign in once. |
| `no model called 'x'` | Show the list it prints; ask which they meant. |
| `refusing a nested second opinion` | You were asked for a second opinion yourself. Answer directly. |
| `not signed in` | The user runs the command it names (`claude auth login` or `codex login`) in a terminal. |
| `Not logged in` from Claude while status says signed in | You are inside a Claude app session: use a subagent (see above). |
| Rejected, approval request failed, or `not signed in`, from Codex asking Claude | First check that you used the exact Codex form above. If you did, the Codex rule from `install.sh` is missing: tell the user to run it. |
| `unknown option` from Claude | Claude Code is too old. The user runs `claude update`. |
