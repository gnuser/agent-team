#!/bin/bash
# Thread Logger - agents call this to log interactions grouped by task
#
# Usage:
#   bash scripts/thread-logger.sh <task_id> <agent_role> <message_type> <message>
#
# Examples:
#   bash scripts/thread-logger.sh T-001 pm STARTED "Researching competitive landscape"
#   bash scripts/thread-logger.sh T-001 pm OUTPUT "PRD written to docs/stages/01-prd.md"
#   bash scripts/thread-logger.sh T-001 architect REQUEST "@backend-dev Need API spec review"
#   bash scripts/thread-logger.sh T-001 team-lead DECISION "Using JWT for auth"
#
# Message types: STARTED | OUTPUT | REQUEST | NOTIFY | ESCALATE | DECISION | COMPLETED | ERROR
#
# Thread log format (JSONL):
#   {"ts":"ISO8601","task":"T-001","agent":"pm","type":"STARTED","msg":"...","slack_ts":"..."}

set -e

# Load .env for Slack credentials (subagents may not inherit parent env)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/../.env" ]; then
  set -a
  source "$SCRIPT_DIR/../.env"
  set +a
fi

TASK_ID="$1"
AGENT_ROLE="$2"
MSG_TYPE="$3"
MESSAGE="$4"

if [ -z "$TASK_ID" ] || [ -z "$AGENT_ROLE" ] || [ -z "$MSG_TYPE" ] || [ -z "$MESSAGE" ]; then
  echo "Usage: bash scripts/thread-logger.sh <task_id> <agent_role> <message_type> <message>"
  exit 1
fi

cd "$(dirname "$0")/.."

THREAD_DIR="docs/threads"
THREAD_LOG="$THREAD_DIR/thread.log"
SLACK_MAP="$THREAD_DIR/slack-threads.json"

mkdir -p "$THREAD_DIR"
touch "$THREAD_LOG"

# Generate timestamp
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Build log entry
ENTRY=$(python3 -c "
import json, sys
print(json.dumps({
    'ts': sys.argv[1],
    'task': sys.argv[2],
    'agent': sys.argv[3],
    'type': sys.argv[4],
    'msg': sys.argv[5]
}))
" "$TS" "$TASK_ID" "$AGENT_ROLE" "$MSG_TYPE" "$MESSAGE")

# Append to thread log
echo "$ENTRY" >> "$THREAD_LOG"

# Send to Slack if configured
if [ -n "$SLACK_BOT_TOKEN" ] && [ -n "$SLACK_CHANNEL" ]; then
  bash scripts/slack-notify.sh "$TASK_ID" "$AGENT_ROLE" "$MSG_TYPE" "$MESSAGE"
fi

echo "$ENTRY"
