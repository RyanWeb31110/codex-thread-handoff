#!/usr/bin/env bash
set -u

hours=24
json_output=false
pattern='Error running remote compact task|responses/compact|stream disconnected before completion|compact failed|compaction failed|failed during context compaction|正在重新连接[[:space:]]*[0-9]+/[0-9]+|reconnecting[[:space:]]*[0-9]*/?[0-9]*|error sending request for url'

usage() {
  echo "用法：bash ~/.codex/skills/thread-handoff/scripts/find-compact-failures.sh [--hours N] [--json]" >&2
}

json_escape() {
  awk 'BEGIN { ORS="" } {
    gsub(/\\/,"\\\\");
    gsub(/"/,"\\\"");
    gsub(/\t/,"\\t");
    gsub(/\r/,"\\r");
    gsub(/\n/,"\\n");
    print;
  }' <<EOF
$1
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --hours)
      shift
      if [ "$#" -eq 0 ] || ! printf '%s' "$1" | grep -Eq '^[0-9]+$'; then
        usage
        exit 2
      fi
      hours="$1"
      ;;
    --json)
      json_output=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage
      exit 2
      ;;
  esac
  shift
done

now="$(date +%s)"
cutoff=$((now - hours * 3600))
codex_home="${CODEX_HOME:-$HOME/.codex}"
app_log_dir="${CODEX_APP_LOG_DIR:-$HOME/Library/Logs/com.openai.codex}"
sessions_dir="$codex_home/sessions"

file_mtime() {
  stat -c '%Y' "$1" 2>/dev/null || stat -f '%m' "$1" 2>/dev/null || echo 0
}

file_mtime_human() {
  epoch="$(file_mtime "$1")"
  date -d "@$epoch" '+%Y-%m-%d %H:%M:%S %z' 2>/dev/null || date -r "$epoch" '+%Y-%m-%d %H:%M:%S %z' 2>/dev/null || echo "未知"
}

candidate_files() {
  if [ -d "$app_log_dir" ]; then
    find "$app_log_dir" -type f 2>/dev/null
  fi

  if [ -d "$sessions_dir" ]; then
    find "$sessions_dir" -type f 2>/dev/null
  fi
}

print_json_matches() {
  first_match=true
  while IFS= read -r match_line; do
    if [ "$first_match" = false ]; then
      printf ','
    fi
    first_match=false
    printf '"%s"' "$(json_escape "$(printf '%s' "$match_line" | sed 's/[[:cntrl:]]//g')")"
  done
}

printed=0

if [ "$json_output" = true ]; then
  printf '{'
  printf '"windowHours":%s,' "$hours"
  printf '"appLogDir":"%s",' "$(json_escape "$app_log_dir")"
  printf '"sessionsDir":"%s",' "$(json_escape "$sessions_dir")"
  printf '"candidates":['
else
  echo "# 最近 Codex compact/断流失败候选"
  echo
  echo "- 时间窗口：最近 $hours 小时"
  echo "- App 日志：$app_log_dir"
  echo "- Sessions：$sessions_dir"
  echo
fi

while IFS= read -r file; do
  [ -f "$file" ] || continue

  mtime="$(file_mtime "$file")"
  [ "$mtime" -ge "$cutoff" ] 2>/dev/null || continue

  matches="$(grep -Ein "$pattern" "$file" 2>/dev/null | head -n 8 || true)"
  [ -n "$matches" ] || continue

  printed=$((printed + 1))
  basename_file="$(basename "$file")"
  session_hint="$(printf '%s' "$basename_file" | sed -nE 's/.*([0-9a-fA-F]{8}-[0-9a-fA-F-]{20,}).*/\1/p' | head -n 1)"
  modified="$(file_mtime_human "$file")"

  if [ "$json_output" = true ]; then
    if [ "$printed" -gt 1 ]; then
      printf ','
    fi
    printf '{'
    printf '"file":"%s",' "$(json_escape "$file")"
    printf '"modified":"%s",' "$(json_escape "$modified")"
    printf '"possibleSessionOrThreadId":"%s",' "$(json_escape "$session_hint")"
    printf '"matches":['
    printf '%s\n' "$matches" | print_json_matches
    printf ']}'
  else
    echo "## 候选 $printed"
    echo
    echo "- 文件：$file"
    echo "- 修改时间：$modified"
    if [ -n "$session_hint" ]; then
      echo "- 可能的 session/thread id：$session_hint"
    fi
    echo
    echo '```text'
    printf '%s\n' "$matches" | sed 's/[[:cntrl:]]//g'
    echo '```'
    echo
  fi
done <<EOF
$(candidate_files)
EOF

if [ "$json_output" = true ]; then
  printf '],'
  printf '"count":%s,' "$printed"
  printf '"note":"%s"' "$(json_escape "这些只是从本地日志/transcript 推断出的 best-effort 候选。日志片段可能包含敏感信息，分享前请先检查。")"
  printf '}\n'
else
  if [ "$printed" -eq 0 ]; then
    echo "最近 $hours 小时内没有找到 compact/断流失败候选。"
    echo
    echo "如果失败发生在其他 Codex home 或日志目录，请设置 CODEX_HOME 或 CODEX_APP_LOG_DIR 后重试。"
  fi

  echo
  echo "注意：这些只是从本地日志/transcript 推断出的 best-effort 候选。日志片段可能包含敏感信息，分享前请先检查。"
fi
