# 恋爱军师

[中文](README.md) · **English**

A Chinese-language skill for general-purpose AI agents: **she sent something and you don't know how to reply, the conversation went cold, or you've written something and can't tell whether to send it.**

> **This skill works in Chinese.** It reads Chinese chat logs and gives back Chinese lines you can copy and send. If you don't date in Chinese, this isn't for you.

## What it's for

> Want to see what it actually produces? [**One full transcript per mode →**](EXAMPLE.md) (nothing trimmed)

**① She just sent something and you're stuck.**

You get 3 complete lines you can copy and send, and they **go in different directions** — change the subject to something she mentioned before, hand the topic back to her, or move things forward — each labeled with what will probably happen after you send it, so you pick. Plus one "don't reply like this," and what that would reveal about you.

**② It went cold and you want to know which step did it.**

Paste the log. First it reads the temperature (cold / warm / hot, with the evidence: how long her replies are, whether she ever asks you anything, whether she extends the topic). Then it quotes the original text to point at **the specific message** where it turned, and names the step where you pushed too hard.

It doesn't feed you false hope:

> You did get things wrong — the interrogation-style questions and asking three times in a row are both real. But even if you'd done every step right, going by this log the result would most likely just be "polite silence" instead of silence. Her interest hasn't moved since her first 「嗯嗯」.
>
> Not every conversation that dies is a wording problem. That's not shameful, and it isn't something you can fix by rephrasing.

**③ You wrote something and can't tell if you should send it.**

Two versions — the safe one and the more forward one — each with its cost, and it **keeps the best line from your original** and tells you why that one stays.

The most useful test here: **are you asking for a relationship, or for a next meeting?** She probably can't answer the first one yet. She can answer the second. Drafts along the lines of "will you give me a chance" almost always have their problem right there — changing what you're asking for beats rewording it.

**④ It will often tell you the problem isn't in that sentence.**

You say "she told me we're not right for each other, but I think she just doesn't know me well enough — help me win her back." The first thing it does is give you your own words back:

> What she gave you was a **conclusion**. You rewrote it as **insufficient information**. Once you do that, the problem turns from "she doesn't want this" into "I haven't shown enough" — and the second one leaves you something to do, which is why you'd rather believe it.

## Install

| If you use | Install into |
|---|---|
| Claude Code | `~/.claude/skills/` (**this one only** — it does not read `~/.agents/skills/`) |
| Codex | `~/.codex/skills/` **or** `~/.agents/skills/`, pick one (both are loaded separately, so putting it in both gives a duplicate entry) |
| Copilot CLI / Gemini CLI / DeepSeek Harness | `~/.agents/skills/` |

> This repo is markdown plus one `install.sh`. No network calls, no `curl | bash`; the only executable file is `install.sh`, about a hundred lines, and you can read it before installing.

**Claude Code**

```bash
git clone https://github.com/sunxin-ai/dating-conversations ~/.claude/skills/dating-conversations
```

**Codex**

```bash
git clone https://github.com/sunxin-ai/dating-conversations ~/.codex/skills/dating-conversations
```

**Copilot CLI / Gemini CLI / DeepSeek Harness**

```bash
git clone https://github.com/sunxin-ai/dating-conversations ~/.agents/skills/dating-conversations
```

> **DSH users**: the web profile does not read skills from disk by default (headless does). Add these to `~/.dsh/profiles/web/cordis.patch.yml` and restart DSH:
>
> ```yaml
> - id: skill-filesystem
>   disabled: false
> - id: tool-skill
>   disabled: false
> ```

Codex and DSH need a fresh session; Claude Code usually picks it up right away.
Cloning straight into the skills directory also leaves the repo's own files in there. Harmless, but if you want it clean (keep `LICENSE` — attribution travels with it):

```bash
cd ~/.claude/skills/dating-conversations && rm -rf .git .gitignore install.sh README*.md EXAMPLE.md
```


**To install into more than one**, use the bundled script. It detects what you have, keeps one real copy and symlinks the rest so the copies can't drift apart:

```bash
git clone https://github.com/sunxin-ai/dating-conversations
cd dating-conversations && ./install.sh
```

`--dry-run` shows what it would do without touching anything.

> **Two gotchas.** Claude Code reads `~/.claude/skills/` only — it does **not** read `~/.agents/skills/`. Codex loads `~/.codex/skills/` and `~/.agents/skills/` as two separate catalogs, so putting the same skill in both gives you a duplicate entry. Pick one.

### Check that it worked

Start a new session and say (in Chinese):

```
她刚回我"哈哈哈你好逗"然后就没了，怎么接
```

If it gives you three complete lines you can send, each labeled with where it takes the conversation, you're set. If nothing happens, it's almost certainly in the wrong directory — check it against the table above.

### Updating

```bash
cd /path/where/you/cloned/dating-conversations && git pull
```

If you installed with `install.sh`, re-running it after a pull will say the target already exists — `rm -rf` the installed directory first, then run it again.

## Using it

No command to type. Just say what's going on — in Chinese:

```
她刚回我"哈哈哈你好逗"然后就没了，怎么接
```
```
这段聊天之后她就不怎么理我了，你看看我哪里说错了：<paste log>
```
```
我想给她发这段，你看行吗：<paste draft>
```

## Two tests you can use on your own

**The neediness test.** If you send this message and she doesn't reply, will it wreck your day? If yes, that message is coming from neediness — don't send it yet.

**Counting soft nos.** 「好呀有机会的话」 (sure, if the chance comes up), 「改天吧」 (some other time), 「最近有点忙」 (I've been busy lately) are all soft nos in Chinese, not scheduling problems. One means stop pushing that particular ask. Two means stop pushing anything. Push a third time and her only remaining options are a hard no or silence — **the silence is something you forced, not something that changed in her.**

## Boundaries

No manipulation tactics — no negging, push-pull, engineered coldness to create anxiety, no invented time pressure. When someone has clearly said they're not interested, it will not give you lines for trying again; it gives you one line for exiting with dignity. It won't invent experiences for you or help you play a character. It won't send anything for you. It won't help with someone who has a partner, a direct report in a reporting relationship, or anyone who is clearly a minor.

The example lines are written for a man pursuing a woman; the reasoning is general, the lines are not.

## Source

- Core: *Models: Attract Women Through Honesty* by Mark Manson
- Attachment styles: *Attached* by Amir Levine & Rachel Heller
- How closeness builds: Arthur Aron's research on mutual self-disclosure

## Layout

```
SKILL.md                entry point: mode routing, the three flows
references/
  models.md             the core ideas (neediness / sharing / vulnerability / polarization),
                        reading temperature, Chinese soft-no phrasings, attachment styles
  phrasebank.md         complete lines you can copy + list of phrases to avoid
install.sh              cross-runtime installer
README.md / README.en.md
EXAMPLE.md              full transcripts, one per mode
LICENSE                 CC BY 4.0
```

## Uninstall

```bash
# Remove wherever you installed it (removing a path that isn't there is harmless)
rm -rf ~/.claude/skills/dating-conversations ~/.codex/skills/dating-conversations ~/.agents/skills/dating-conversations
```

## License

[CC BY 4.0](LICENSE) © 2026 [sunxin-ai](https://github.com/sunxin-ai)

Copy, modify, redistribute — commercially too. Just credit the source.
