# Use Cases

This page explains where `thread-handoff` fits in OpenAI Codex recovery workflows.

## Recover From `responses/compact`

When a Codex thread fails during automatic or manual context compaction, the old thread may stop accepting useful follow-up prompts. `thread-handoff` helps create a new thread that starts from repository facts instead of incomplete chat history.

Recommended flow:

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh
bash ~/.codex/skills/thread-handoff/scripts/collect-handoff.sh "Continue the failed Codex thread goal"
```

For automation, use JSON output:

```bash
bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh --json
```

## Recover From Stream Disconnects

Use this skill when Codex shows errors such as:

```text
stream disconnected before completion
error sending request for url
reconnecting 5/5
正在重新连接5/5
```

The scanner searches recent local logs and Codex session files for those signals. It reports candidates, not a guaranteed single source of truth.

## Continue Long Coding Tasks

For long-running implementation work, a fresh Codex thread should not guess from old conversation state. The generated handoff prompt tells the new thread to inspect:

- `AGENTS.md`
- nested project instructions
- `git status`
- `git diff`
- changed files
- planning files such as `docs/plantree` or `openspec`

## Parallel Codex Sessions

If several Codex sessions are running at once, `thread-handoff` can help narrow down likely failed sessions by time window and error text. Match the candidate timestamp with the project and task you remember.

## Chinese-First Handoff Prompts

The skill instructions and generated handoff prompts are Chinese-first. English is retained for commands, file paths, and exact error strings so search and debugging remain precise.
