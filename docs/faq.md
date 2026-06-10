# FAQ

## Can this skill automatically find the exact failed Codex thread?

Not always. It scans local logs and session transcripts for compact, stream disconnect, and reconnect failure signals. If the log includes a session or thread id, the script prints it as a possible hint. Otherwise, it reports best-effort candidates.

## Does it fix the original Codex thread?

No. It helps you create a new thread with a strong handoff prompt. The new thread continues from repository state instead of depending on the broken transcript.

## Does it modify my repository?

No. The bundled scripts are read-only. They inspect Git state and print Markdown output.

## Does it call OpenAI or any paid API?

No. The scripts do not make network calls and do not invoke paid generation APIs.

## Why is the generated handoff in Chinese?

The skill was designed for Chinese user-facing workflows. It keeps exact English error strings such as `responses/compact` and `stream disconnected before completion` because those are useful for search and debugging.

## Where should I install it?

Install it globally:

```bash
git clone https://github.com/RyanWeb31110/codex-thread-handoff.git ~/.codex/skills/thread-handoff
```

Restart Codex or open a new session after installation.
