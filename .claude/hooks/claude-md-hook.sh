#!/bin/bash
# Claude Code PreToolUse 훅 - CLAUDE.md 수정 알림
#
# Edit/Write 도구가 CLAUDE.md 파일을 수정하기 직전에 실행됩니다.
# 터미널에 경고를 띄우고, SLACK_WEBHOOK_URL이 설정되어 있으면 Slack으로도 알립니다.
# 알림 전용이므로 수정을 차단하지 않습니다 (항상 exit 0).

INPUT=$(cat)
FILE_PATH=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty')

# CLAUDE.md가 아니면 종료
[ "$(basename -- "$FILE_PATH")" = "CLAUDE.md" ] || exit 0

TOOL_NAME=$(printf '%s' "$INPUT" | jq -r '.tool_name // empty')

# Slack 알림 (선택)
if [ -f "$CLAUDE_PROJECT_DIR/.env" ]; then
    source "$CLAUDE_PROJECT_DIR/.env" >/dev/null 2>&1
fi

if [ -n "$SLACK_WEBHOOK_URL" ]; then
    PAYLOAD=$(jq -n \
        --arg project "$(basename "$CLAUDE_PROJECT_DIR")" \
        --arg file "$FILE_PATH" \
        --arg tool "$TOOL_NAME" \
        --arg time "$(date '+%Y-%m-%d %H:%M:%S')" \
        '{channel: "#claude-code", username: "Claude Code", icon_emoji: ":memo:",
          text: "📝 CLAUDE.md 수정 알림\n\n프로젝트: \($project)\n파일: \($file)\n도구: \($tool)\n시간: \($time)"}')

    curl -s --max-time 5 -X POST \
        --data-urlencode "payload=$PAYLOAD" \
        "$SLACK_WEBHOOK_URL" >/dev/null 2>&1
fi

# 터미널(UI)에 경고 표시
jq -n --arg file "$FILE_PATH" '{systemMessage: "📝 CLAUDE.md 파일이 수정됩니다: \($file)"}'
exit 0
