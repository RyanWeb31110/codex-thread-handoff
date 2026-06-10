#!/usr/bin/env bash
set -u

goal="${1:-}"

if ! git_root="$(git rev-parse --show-toplevel 2>/dev/null)"; then
  echo "请在 Git 仓库内运行这个 helper。" >&2
  exit 1
fi

cd "$git_root" || exit 1

branch="$(git branch --show-current 2>/dev/null || true)"
if [ -z "$branch" ]; then
  branch="（detached 或未知）"
fi

echo "# Codex 线程接力"
echo
echo "这是从一个上下文压缩失败的 Codex 线程接续。"
echo "不要依赖旧线程上下文。请先读取仓库状态、AGENTS.md、git status、git diff 和列出的规划文件。"
echo
echo "## 当前目标"
echo
if [ -n "$goal" ]; then
  echo "$goal"
else
  echo "TODO：描述失败线程原本要完成的目标。"
fi
echo
echo "## 仓库"
echo
echo "- 根目录：$git_root"
echo "- 当前分支：$branch"
echo
echo "## Git Status"
echo
echo '```text'
git status --short
echo '```'
echo
echo "## Diff 摘要"
echo
echo '```text'
git diff --stat
echo '```'
echo
echo "## 改动文件"
echo
echo '```text'
git diff --name-only
git ls-files --others --exclude-standard
echo '```'
echo
echo "## 需要读取的指令文件"
echo
echo '```text'
find . -name AGENTS.md -not -path './.git/*' -print | sed 's#^\./##'
echo '```'
echo
echo "## 可能相关的规划文件"
echo
echo '```text'
find docs/plantree openspec -type f \( -name 'README.md' -o -name 'roadmap.md' -o -name 'implementation-status.md' -o -name 'tasks.md' \) 2>/dev/null | sort
echo '```'
echo
echo "## 已知完成内容"
echo
echo "TODO：如果知道，列出失败线程已经完成的内容。"
echo
echo "## 失败/接力点"
echo
echo "原线程在上下文压缩时失败，例如 responses/compact 或 stream disconnected before completion。"
echo
echo "## 下一步"
echo
echo "1. 读取与改动路径相关的指令文件。"
echo "2. 编辑前先检查 git status 和改动文件。"
echo "3. 从仓库实际状态继续，不要根据旧聊天做假设。"
echo "4. 对改变的行为运行有针对性的验证。"
echo "5. 如果这项工作跨会话推进，更新 plan/status 文档。"
echo
echo "## 验证"
echo
echo "TODO：补充已运行和仍需运行的验证命令。"
