# Codex Thread Handoff

`thread-handoff` 是一个 **OpenAI Codex skill**，用于在 Codex 线程因为上下文压缩失败、断流或重连失败而无法继续时，快速生成中文接力信息，让新线程从仓库真实状态继续工作。

它面向这些高频场景：Codex thread recovery、Codex compact failure、stuck Codex session、stream disconnected、reconnecting 5/5、context compaction handoff、AI coding agent handoff。

它适合处理这类错误：

```text
responses/compact
stream disconnected before completion
compact failed
正在重新连接5/5
error sending request for url
```

## 功能

- 扫描最近 24 小时的 Codex compact/断流失败候选。
- 收集当前 Git 仓库状态、分支、diff 摘要、改动文件和相关 `AGENTS.md`。
- 生成中文 Markdown 接力 prompt，可直接粘贴到新的 Codex 线程。
- 全流程只读，不修改工作区，不联网，不调用付费 API。

## 适合谁

- 经常并行多个 Codex 会话，需要快速定位疑似失败线程的开发者。
- 遇到 `responses/compact`、`stream disconnected before completion` 或“正在重新连接 5/5”的 Codex 用户。
- 希望把失败线程安全迁移到新线程，并让新线程从 `git status`、`git diff` 和项目指令重新建立上下文的 AI coding workflow。

## 安装

复制到全局 Codex skills 目录：

```bash
mkdir -p ~/.codex/skills
git clone https://github.com/RyanWeb31110/codex-thread-handoff.git ~/.codex/skills/thread-handoff
```

重开 Codex 会话后，搜索或调用 `thread-handoff`。

## 使用

扫描最近 24 小时失败候选：

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh
```

扫描更长时间窗：

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh --hours 72
```

在仓库根目录生成接力 prompt：

```bash
bash ~/.codex/skills/thread-handoff/scripts/collect-handoff.sh "继续原线程目标"
```

## 注意

- 扫描结果是 best-effort 候选，不保证能唯一定位失败线程。
- 日志或 transcript 可能包含敏感信息，分享前请先检查。
- 这个 skill 不会重试失败的付费生成或付费 API 调用。

## Keywords

OpenAI Codex, Codex skill, Codex thread handoff, Codex recovery, Codex compact failure, responses/compact, stream disconnected, reconnecting 5/5, context compaction, AI coding agent recovery, developer productivity.

## License

MIT
