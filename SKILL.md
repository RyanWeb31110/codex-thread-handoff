---
name: thread-handoff
description: 当 Codex 线程因为自动/手动上下文压缩失败、断流、重连失败而无法继续时使用，例如 "responses/compact"、"stream disconnected"、"compact failed"、"正在重新连接 5/5"、"error sending request for url"。用于扫描最近失败候选、收集仓库状态、生成中文接力提示，或在不依赖旧 transcript 的情况下启动替代线程。
---

# Thread Handoff

当 Codex 线程因上下文压缩失败、断流、重连失败无法继续，原会话卡住，或用户需要可重复的“新线程接力”流程时，使用这个 skill。

默认使用中文回复用户。命令名、错误关键词、文件路径和代码片段可以保留英文。

## 目标

在不依赖坏掉线程隐藏上下文的前提下恢复推进。把工作区状态、规划文件和用户提供的摘要视为事实来源。

## 安全规则

- 不要把失败的付费生成或付费 API 调用当作恢复流程的一部分重试。
- 不要假设旧 transcript 完整或一定可恢复。
- 除非用户明确要求，不要 revert、clean、reset、stash 或覆盖工作区改动。
- 优先做只读盘点：Git 状态、改动文件、相关 `AGENTS.md`、plan/status 文档，以及用户提供的最近测试输出。
- 如果检查日志或 session transcript，提醒用户其中可能包含敏感信息。

## 恢复流程

1. 确认恢复目标：
   - 在新线程继续同一个实现任务。
   - 只生成接力 prompt。
   - 检查旧 session/log 文件补充上下文。
2. 收集当前仓库状态：
   - `git status --short`
   - 当前分支
   - 改动文件列表和 diff 摘要
   - 相关根目录或嵌套 `AGENTS.md`
   - 如存在，读取相关 plan-tree `implementation-status.md`、roadmap 或 task 文档
3. 只读取理解下一步所需的文件。LobeHub 工作还要遵循 `lobehub/AGENTS.md`。
4. 生成简洁中文接力内容：
   - 当前目标
   - 已知完成内容
   - 改动文件
   - 阻塞点或失败点
   - 下一步建议
   - 已运行或仍需运行的验证
   - 明确要求新线程读取仓库状态，而不是相信旧聊天历史
5. 如果用户明确要求创建替代线程，使用 Codex thread 工具启动新的 local 或 worktree 线程，并把接力 prompt 作为初始指令。

## 本地 Helper

在仓库根目录生成接力 prompt：

```bash
bash ~/.codex/skills/thread-handoff/scripts/collect-handoff.sh
```

也可以传入目标：

```bash
bash ~/.codex/skills/thread-handoff/scripts/collect-handoff.sh "继续 SPA startup performance 工作"
```

该 helper 是只读的，会输出一段可直接粘贴到新 Codex 线程的 Markdown 接力 prompt。

扫描最近 compact/断流失败候选：

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh
```

默认扫描最近 24 小时的 `$CODEX_HOME/sessions` 和 macOS Codex app 日志 `~/Library/Logs/com.openai.codex`。它会匹配 compact、stream disconnected、reconnecting、正在重新连接、error sending request for url 等信号，只输出 best-effort 候选；日志格式可能随 Codex 版本变化。

扫描不同时间窗：

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh --hours 72
```

输出机器可读 JSON：

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh --json
```

## 接力 Prompt 结构

```text
这是从一个上下文压缩失败的 Codex 线程接续。
不要依赖旧线程上下文。请先读取仓库状态、AGENTS.md、git status、git diff 和列出的规划文件。

当前目标：
...

已知完成内容：
...

改动文件：
...

失败/接力点：
...

下一步：
...

验证：
...
```

## 何时使用 Plan Tree

如果任务有长期规划状态或跨多个会话，在新线程稳定后更新相关 `docs/plantree/` `implementation-status.md` 或 roadmap。保持活跃 handoff 简短；必要时把旧证据移入 history。
