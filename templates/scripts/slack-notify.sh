#!/bin/bash
# Slack Bot Token integration - sends threaded messages per task
#
# Environment variables:
#   SLACK_BOT_TOKEN  - xoxb-... Bot User OAuth Token
#   SLACK_CHANNEL    - Channel ID (e.g. C01ABCDEF)
#
# Each task gets its own Slack thread. The first message for a task creates
# the thread (parent), subsequent messages reply in-thread.
#
# Thread mapping stored in docs/threads/slack-threads.json

set -e

TASK_ID="$1"
AGENT_ROLE="$2"
MSG_TYPE="$3"
MESSAGE="$4"

if [ -z "$SLACK_BOT_TOKEN" ] || [ -z "$SLACK_CHANNEL" ]; then
  exit 0  # Slack not configured, skip silently
fi

cd "$(dirname "$0")/.."

SLACK_MAP="docs/threads/slack-threads.json"

# Initialize slack threads map if needed
if [ ! -f "$SLACK_MAP" ]; then
  echo '{}' > "$SLACK_MAP"
fi

# Use a single Python script for all Slack logic to avoid injection issues
python3 - "$SLACK_MAP" "$TASK_ID" "$AGENT_ROLE" "$MSG_TYPE" "$MESSAGE" "$SLACK_BOT_TOKEN" "$SLACK_CHANNEL" << 'PYEOF'
import json, sys, urllib.request, urllib.error, os

slack_map_path = sys.argv[1]
task_id = sys.argv[2]
agent_role = sys.argv[3]
msg_type = sys.argv[4]
message = sys.argv[5]
bot_token = sys.argv[6]
channel = sys.argv[7]

# Format message
icons = {
    "STARTED": ":rocket:", "OUTPUT": ":white_check_mark:",
    "REQUEST": ":question:", "NOTIFY": ":bell:",
    "ESCALATE": ":rotating_light:", "DECISION": ":scales:",
    "COMPLETED": ":tada:", "ERROR": ":x:"
}
icon = icons.get(msg_type, ":speech_balloon:")
formatted = f"{icon} *[{agent_role}]* `{msg_type}`\n{message}"

# Load thread mapping
try:
    with open(slack_map_path) as f:
        thread_map = json.load(f)
except (FileNotFoundError, json.JSONDecodeError):
    thread_map = {}

thread_ts = thread_map.get(task_id, "")

def slack_post(payload):
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        "https://slack.com/api/chat.postMessage",
        data=data,
        headers={
            "Authorization": f"Bearer {bot_token}",
            "Content-Type": "application/json"
        }
    )
    try:
        with urllib.request.urlopen(req) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.URLError as e:
        print(f"Slack API error: {e}", file=sys.stderr)
        return {"ok": False}

if not thread_ts:
    # Create new thread (parent message)
    result = slack_post({
        "channel": channel,
        "text": f":thread: *Task {task_id}*\n{formatted}",
        "unfurl_links": False
    })
    if result.get("ok"):
        new_ts = result["ts"]
        thread_map[task_id] = new_ts
        with open(slack_map_path, "w") as f:
            json.dump(thread_map, f, indent=2)
    else:
        print(f"Slack error: {result.get('error', 'unknown')}", file=sys.stderr)
else:
    # Reply in existing thread
    slack_post({
        "channel": channel,
        "thread_ts": thread_ts,
        "text": formatted,
        "unfurl_links": False
    })
PYEOF
