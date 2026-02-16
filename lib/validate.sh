#!/bin/bash
# Post-scaffold validation for agent-team CLI

run_validate() {
  local PROJECT_DIR="${1:-}"

  if [ -z "$PROJECT_DIR" ]; then
    error "Usage: agent-team validate <directory>"
  fi

  if [ ! -d "$PROJECT_DIR" ]; then
    error "Directory not found: $PROJECT_DIR"
  fi

  echo -e "${BOLD}=== agent-team validate ===${NC}"
  echo "Validating: $PROJECT_DIR"
  echo ""

  local ERRORS=0
  local WARNINGS=0

  # Check required files exist
  check_file() {
    local file="$1"
    local desc="$2"
    if [ ! -f "$PROJECT_DIR/$file" ]; then
      echo -e "  ${RED}FAIL${NC} Missing: $file ($desc)"
      ERRORS=$((ERRORS + 1))
    else
      echo -e "  ${GREEN}OK${NC}   $file"
    fi
  }

  check_executable() {
    local file="$1"
    local desc="$2"
    if [ ! -f "$PROJECT_DIR/$file" ]; then
      echo -e "  ${RED}FAIL${NC} Missing: $file ($desc)"
      ERRORS=$((ERRORS + 1))
    elif [ ! -x "$PROJECT_DIR/$file" ]; then
      echo -e "  ${RED}FAIL${NC} Not executable: $file"
      ERRORS=$((ERRORS + 1))
    else
      echo -e "  ${GREEN}OK${NC}   $file (executable)"
    fi
  }

  check_dir() {
    local dir="$1"
    if [ ! -d "$PROJECT_DIR/$dir" ]; then
      echo -e "  ${RED}FAIL${NC} Missing directory: $dir"
      ERRORS=$((ERRORS + 1))
    else
      echo -e "  ${GREEN}OK${NC}   $dir/"
    fi
  }

  # 1. Core files
  echo -e "${BOLD}Core Files${NC}"
  check_executable "launcher.sh" "tmux orchestration"
  check_file "CLAUDE.md" "project instructions"
  check_file ".gitignore" "git ignore"
  check_file ".env.example" "environment template"
  echo ""

  # 2. Claude config
  echo -e "${BOLD}Claude Configuration${NC}"
  check_file ".claude/settings.json" "claude settings"
  check_file ".claude/memory/global.md" "global memory"
  check_dir ".claude/agents"
  check_dir ".claude/skills/common"
  check_dir ".claude/skills/roles"
  echo ""

  # 3. Validate JSON files
  echo -e "${BOLD}JSON Validation${NC}"
  for json_file in ".claude/settings.json" "docs/stages/status.json"; do
    if [ -f "$PROJECT_DIR/$json_file" ]; then
      if python3 -c "import json; json.load(open('$PROJECT_DIR/$json_file'))" 2>/dev/null; then
        echo -e "  ${GREEN}OK${NC}   $json_file (valid JSON)"
      else
        echo -e "  ${RED}FAIL${NC} $json_file (invalid JSON)"
        ERRORS=$((ERRORS + 1))
      fi
    fi
  done
  echo ""

  # 4. Scripts
  echo -e "${BOLD}Scripts${NC}"
  check_executable "scripts/quality-gate.sh" "quality gate"
  check_executable "scripts/thread-logger.sh" "thread logger"
  check_executable "scripts/thread-monitor.sh" "thread monitor"
  check_executable "scripts/slack-notify.sh" "slack integration"
  echo ""

  # 5. OpenSpec
  echo -e "${BOLD}OpenSpec${NC}"
  check_file "openspec/config.yaml" "project config"
  check_file "openspec/project.md" "project overview"
  check_dir "openspec/specs/product"
  check_dir "openspec/specs/architecture"
  echo ""

  # 6. Stage tracking
  echo -e "${BOLD}Stage Tracking${NC}"
  check_file "docs/stages/status.json" "stage status"
  check_dir "docs/threads"
  echo ""

  # 7. Core agent definitions (always required)
  echo -e "${BOLD}Agent Definitions${NC}"
  check_file ".claude/agents/team-lead.md" "team lead agent"
  check_file ".claude/agents/pm.md" "PM agent"
  check_file ".claude/agents/architect.md" "architect agent"
  check_file ".claude/agents/qa-engineer.md" "QA engineer agent"
  echo ""

  # 8. Common skills
  echo -e "${BOLD}Common Skills${NC}"
  for skill in stage-awareness doc-writer git-workflow team-communication handoff-protocol quality-standards self-evolution thread-logging; do
    check_file ".claude/skills/common/${skill}.md" "$skill skill"
  done
  echo ""

  # 9. Role skills match agents
  echo -e "${BOLD}Agent/Skill Consistency${NC}"
  for agent_file in "$PROJECT_DIR/.claude/agents/"*.md; do
    if [ -f "$agent_file" ]; then
      local agent_name
      agent_name=$(basename "$agent_file" .md)
      if [ -f "$PROJECT_DIR/.claude/skills/roles/${agent_name}.md" ]; then
        echo -e "  ${GREEN}OK${NC}   Agent $agent_name has matching role skill"
      else
        echo -e "  ${RED}FAIL${NC} Agent $agent_name missing role skill at .claude/skills/roles/${agent_name}.md"
        ERRORS=$((ERRORS + 1))
      fi
    fi
  done
  echo ""

  # 10. No template markers remaining
  echo -e "${BOLD}Template Marker Check${NC}"
  local marker_count
  marker_count=$(grep -r '{{' "$PROJECT_DIR" --include='*.md' --include='*.json' --include='*.yaml' --include='*.sh' --include='*.toml' -l 2>/dev/null | grep -v '.git/' | wc -l | tr -d ' ')
  if [ "$marker_count" -gt 0 ]; then
    echo -e "  ${RED}FAIL${NC} Found unresolved template markers in $marker_count file(s):"
    grep -r '{{' "$PROJECT_DIR" --include='*.md' --include='*.json' --include='*.yaml' --include='*.sh' --include='*.toml' -l 2>/dev/null | grep -v '.git/' | while read -r f; do
      echo -e "    - ${f#$PROJECT_DIR/}"
    done
    ERRORS=$((ERRORS + 1))
  else
    echo -e "  ${GREEN}OK${NC}   No unresolved template markers"
  fi
  echo ""

  # 11. Git repo
  echo -e "${BOLD}Git Repository${NC}"
  if [ -d "$PROJECT_DIR/.git" ]; then
    echo -e "  ${GREEN}OK${NC}   Git repository initialized"
  else
    echo -e "  ${YELLOW}WARN${NC} Git repository not initialized"
    WARNINGS=$((WARNINGS + 1))
  fi
  echo ""

  # Summary
  echo -e "${BOLD}=== Validation Summary ===${NC}"
  if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}All checks passed!${NC}"
    if [ $WARNINGS -gt 0 ]; then
      echo -e "${YELLOW}$WARNINGS warning(s)${NC}"
    fi
    return 0
  else
    echo -e "${RED}$ERRORS error(s) found${NC}"
    if [ $WARNINGS -gt 0 ]; then
      echo -e "${YELLOW}$WARNINGS warning(s)${NC}"
    fi
    return 1
  fi
}
