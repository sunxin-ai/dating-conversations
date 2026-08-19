# 恋爱军师

**中文** · [English](README.en.md)

给通用 AI Agent 用的中文 skill：**她发来的一条不知道怎么接、聊着聊着凉了、写好的话拿不准该不该发——这些时候用。**

## 能解决什么问题

> 想先看它到底吐出来什么？[**三个模式各一次完整实录 →**](EXAMPLE.md)（一个字没删）

**① 她刚发来一条，你不知道怎么接。**

给你 3 个能直接复制发出去的整句，**去向互不相同**——换轨、把话头转回她、往前推一步——每个下面标明"这么发之后大概率会发生什么"，让你自己挑。外加一个"别这么回"，以及它会露出什么。

**② 聊凉了，想知道哪一步做错了。**

把记录贴进去。它先给温度判断（冷/温/热，附依据：她的回复长度、有没有主动提问、有没有延展），再引用原文指到**具体哪一条**是转折点，说清你哪一步用力过猛。

它不喂假希望：

> 你确实有做错的地方，查户口和三连追约都是真的。但就算这次每一步你都做对了，凭这段记录看，结果大概率也只是从"不回"变成"客气地不回"。她的兴趣度从第一条「嗯嗯」开始就没动过。
>
> 不是所有的没下文都是话术问题。这不丢人，也不是你能靠改措辞修好的东西。

**③ 写好了一段，拿不准该不该发。**

给稳妥版和更进一步版两版，各标代价，并且**保留你原文里最好的那一句**告诉你为什么留。

最有用的一条判据是：**你要的是一个关系，还是下一次见面？** 前者她现在多半答不了，后者她能答。"你愿意给我一个机会吗"这类草稿，问题几乎总在这儿——把要的东西换掉，比改措辞有用得多。

**④ 它经常会告诉你"问题不在这句话上"。**

你说"她说我们不合适，但我觉得她只是还不够了解我，帮我想想怎么挽回"，它第一件事是把你的话还原：

> 她给的是**结论**，你把它改写成了**信息不足**。改完之后，问题就从"她不要"变成了"我展示得还不够"——后者你有事可做，所以你更愿意相信后者。

## 装

| 你在用 | 装到哪 |
|---|---|
| Claude Code | `~/.claude/skills/` （**只认这一个**，不读 `~/.agents/skills/`）|
| Codex | `~/.codex/skills/` 或 `~/.agents/skills/`，**二选一**（两个目录会被分别加载，都放会出现重复条目）|
| Copilot CLI / Gemini CLI / DeepSeek Harness | `~/.agents/skills/` |

> 仓库里只有 markdown 和一个 `install.sh`。不联网、不 `curl | bash`；唯一的可执行文件就是 `install.sh`，一百来行，装之前可以自己读完。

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

> **DSH 用户注意**：web 端默认不读磁盘 skill（headless 端是读的）。在 `~/.dsh/profiles/web/cordis.patch.yml` 里加上这两条，然后重启 DSH：
>
> ```yaml
> - id: skill-filesystem
>   disabled: false
> - id: tool-skill
>   disabled: false
> ```

Codex / DSH 需要重开一个会话才认；Claude Code 通常当场就能认到。
用 `git clone` 直装的话，仓库自己的文件会跟着留在 skill 目录里。不影响使用，想弄干净就顺手删掉（`LICENSE` 留着，署名要跟着走）：

```bash
cd ~/.claude/skills/dating-conversations && rm -rf .git .gitignore install.sh README*.md EXAMPLE.md
```


**装多个环境**，用自带脚本，它会自动检测你装了哪些工具，真身放一处、其余软链指过去，避免多份内容漂移：

```bash
git clone https://github.com/sunxin-ai/dating-conversations
cd dating-conversations && ./install.sh
```

加 `--dry-run` 可以先看它要做什么。

> **两个坑**：Claude Code 只读 `~/.claude/skills/`，**不读** `~/.agents/skills/`。Codex 会把 `~/.codex/skills/` 和 `~/.agents/skills/` 当成两个独立目录分别加载，同一个 skill 放两边会出现重复条目——二选一。

### 确认装好了

重开会话后随便说一句：

```
她刚回我"哈哈哈你好逗"然后就没了，怎么接
```

它给你三个能直接发的整句，每个下面标着会把对话带到哪，就是装好了。什么反应都没有的话，多半是装错了目录——回头对一下上面那张表。

### 更新

```bash
cd /你/clone/到的/路径/dating-conversations && git pull
```

用 `install.sh` 装的，`git pull` 之后再跑一次脚本，它会提示已存在——先 `rm -rf` 掉目标目录再跑即可。

（注意：上面那条手动清理命令会删掉 README，`git pull` 时它会被恢复回来，属正常。）

## 怎么用

不用打命令，直接说事：

```
她刚回我"哈哈哈你好逗"然后就没了，怎么接
```
```
这段聊天之后她就不怎么理我了，你看看我哪里说错了：<贴记录>
```
```
我想给她发这段，你看行吗：<贴草稿>
```

## 两条你自己也能用的判据

**匮乏判据**：这条消息发出去，如果她不回，你会不会难受到影响今天？会——那这条是从匮乏里发出来的，先别发。

**软拒绝计数**：「好呀有机会的话」「改天吧」「最近有点忙」在中文里都是软拒绝，不是日程问题。出现一次停止推进当前诉求，两次停止推进任何诉求。连推三次，对方就只剩硬拒绝和不回两条路——**不回是被逼出来的，不是她突然变了。**

## 边界

不给操纵型工具（打压、推拉、故意冷淡制造焦虑、编时间压力）。对方明确说了不想继续时，不给"怎么再试一次"的话术，只给一句体面收场的话。不帮你编经历、装人设。不代发。涉及已有伴侣的人、职权关系里的下属、明显未成年，不做。

例句是按男生追女生写的，判据通用，例句需要自己换。

## 底本

- 主干：Mark Manson《Models: Attract Women Through Honesty》
- 依恋类型：Amir Levine & Rachel Heller《Attached》
- 亲密感的逐级建立：Arthur Aron 关于相互暴露的实验研究

## 目录

```
SKILL.md                入口：模式路由、三条流程
references/
  models.md             内核（匮乏/分享/脆弱/极化）、温度读法、中文软拒绝句式、依恋类型
  phrasebank.md         可直接复制的整句 + 禁用句清单
install.sh              跨运行时安装脚本
README.md / README.en.md
EXAMPLE.md              三个模式的完整实录
LICENSE                 CC BY 4.0
```

## 卸载

```bash
# 装到哪就删哪（下面三个删不存在的也不报错）
rm -rf ~/.claude/skills/dating-conversations ~/.codex/skills/dating-conversations ~/.agents/skills/dating-conversations
```

## License

[CC BY 4.0](LICENSE) © 2026 [sunxin-ai](https://github.com/sunxin-ai)

随便用、随便改、随便分发，注明出处即可。
