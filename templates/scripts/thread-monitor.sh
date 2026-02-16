#!/bin/bash
# Thread Monitor - displays task-grouped thread view
# Designed to run in a tmux pane for real-time monitoring
#
# Usage: bash scripts/thread-monitor.sh [--follow]
#   --follow: continuously watch for new entries (like tail -f)

set -e
cd "$(dirname "$0")/.."

THREAD_LOG="docs/threads/thread.log"
FOLLOW="${1:-}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

color_for_type() {
  case "$1" in
    STARTED)   echo "$CYAN" ;;
    OUTPUT)    echo "$GREEN" ;;
    REQUEST)   echo "$YELLOW" ;;
    NOTIFY)    echo "$BLUE" ;;
    ESCALATE)  echo "$RED" ;;
    DECISION)  echo "$MAGENTA" ;;
    COMPLETED) echo "$GREEN" ;;
    ERROR)     echo "$RED" ;;
    *)         echo "$NC" ;;
  esac
}

icon_for_type() {
  case "$1" in
    STARTED)   echo ">>" ;;
    OUTPUT)    echo "++" ;;
    REQUEST)   echo "??" ;;
    NOTIFY)    echo "--" ;;
    ESCALATE)  echo "!!" ;;
    DECISION)  echo "==" ;;
    COMPLETED) echo "OK" ;;
    ERROR)     echo "XX" ;;
    *)         echo ".." ;;
  esac
}

render_threads() {
  clear
  echo -e "${BOLD}=== Agent Thread Monitor ===${NC}"
  echo -e "${DIM}$(date -u +"%Y-%m-%d %H:%M:%S UTC")${NC}"
  echo ""

  if [ ! -f "$THREAD_LOG" ] || [ ! -s "$THREAD_LOG" ]; then
    echo -e "${DIM}No thread entries yet. Waiting...${NC}"
    return
  fi

  # Group entries by task and display
  python3 -c "
import json, sys

entries = []
with open('$THREAD_LOG') as f:
    for line in f:
        line = line.strip()
        if line:
            try:
                entries.append(json.loads(line))
            except:
                pass

# Group by task
tasks = {}
for e in entries:
    tid = e.get('task', '?')
    if tid not in tasks:
        tasks[tid] = []
    tasks[tid].append(e)

# Display each task thread
for tid in tasks:
    thread = tasks[tid]
    latest_type = thread[-1].get('type', '')
    status_icon = '${GREEN}OK${NC}' if latest_type == 'COMPLETED' else ('${RED}!!${NC}' if latest_type in ('ERROR', 'ESCALATE') else '${CYAN}..${NC}')

    # Thread header
    agents = sorted(set(e.get('agent', '?') for e in thread))
    print(f'\033[1m[{tid}]\033[0m ({len(thread)} msgs) agents: {\", \".join(agents)}')
    print(f'  \033[2m{\"─\" * 60}\033[0m')

    # Show entries (last 10 per task to keep display manageable)
    show = thread[-10:] if len(thread) > 10 else thread
    if len(thread) > 10:
        print(f'  \033[2m... {len(thread) - 10} earlier messages\033[0m')

    for e in show:
        ts = e.get('ts', '?')[11:19]  # HH:MM:SS
        agent = e.get('agent', '?')
        mtype = e.get('type', '?')
        msg = e.get('msg', '')
        # Truncate long messages
        if len(msg) > 80:
            msg = msg[:77] + '...'

        # Color based on type
        colors = {
            'STARTED': '\033[36m', 'OUTPUT': '\033[32m', 'REQUEST': '\033[33m',
            'NOTIFY': '\033[34m', 'ESCALATE': '\033[31m', 'DECISION': '\033[35m',
            'COMPLETED': '\033[32m', 'ERROR': '\033[31m'
        }
        icons = {
            'STARTED': '>>', 'OUTPUT': '++', 'REQUEST': '??',
            'NOTIFY': '--', 'ESCALATE': '!!', 'DECISION': '==',
            'COMPLETED': 'OK', 'ERROR': 'XX'
        }
        c = colors.get(mtype, '')
        icon = icons.get(mtype, '..')
        reset = '\033[0m'

        print(f'  {c}{icon}{reset} \033[2m{ts}\033[0m [{agent:15s}] {c}{mtype:10s}{reset} {msg}')

    print()
" 2>/dev/null || echo -e "${DIM}Waiting for valid entries...${NC}"
}

if [ "$FOLLOW" = "--follow" ]; then
  while true; do
    render_threads
    sleep 3
  done
else
  render_threads
fi
