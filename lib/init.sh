#!/usr/bin/env bash
# Interactive init flow for agent-team CLI

run_init() {
  local OUT_DIR=""
  local PRESET=""

  # Parse args
  while [ $# -gt 0 ]; do
    case "$1" in
      --preset)
        PRESET="$2"
        shift 2
        ;;
      *)
        OUT_DIR="$1"
        shift
        ;;
    esac
  done

  if [ -z "$OUT_DIR" ]; then
    error "Usage: agent-team init <directory> [--preset <name>]"
  fi

  # Resolve to absolute path
  if [ -d "$(dirname "$OUT_DIR")" ]; then
    OUT_DIR="$(cd "$(dirname "$OUT_DIR")" && pwd)/$(basename "$OUT_DIR")"
  else
    OUT_DIR="$PWD/$(basename "$OUT_DIR")"
  fi

  if [ -d "$OUT_DIR" ] && [ "$(ls -A "$OUT_DIR" 2>/dev/null)" ]; then
    error "Directory $OUT_DIR is not empty"
  fi

  echo -e "${BOLD}=== agent-team init ===${NC}"
  echo ""

  local project_basename
  project_basename="$(basename "$OUT_DIR")"

  if [ -n "$PRESET" ]; then
    # Non-interactive mode with preset
    TMPL_PROJECT_NAME="$project_basename"
    TMPL_PROJECT_DESC="A project scaffolded with agent-team"
    TMPL_SESSION_NAME="$project_basename"
    TMPL_TMUX_PATH="$(detect_tmux_path)"
    apply_preset "$PRESET"
  else
    # Interactive mode
    echo -e "${BOLD}Project Setup${NC}"
    read -rp "Project name [$project_basename]: " input_name
    TMPL_PROJECT_NAME="${input_name:-$project_basename}"

    read -rp "Project description: " input_desc
    TMPL_PROJECT_DESC="${input_desc:-A project scaffolded with agent-team}"

    TMPL_SESSION_NAME="$TMPL_PROJECT_NAME"

    local tmux_path
    tmux_path="$(detect_tmux_path)"
    read -rp "Tmux path [$tmux_path]: " input_tmux
    TMPL_TMUX_PATH="${input_tmux:-$tmux_path}"

    echo ""

    # Tech stack
    echo -e "${BOLD}Tech Stack${NC}"
    echo "  1) fullstack-web3     Rust/Axum + React/Vite + Solidity/Foundry"
    echo "  2) fullstack-web      Rust/Axum + React/Vite"
    echo "  3) fullstack-node     Node/Express + React/Vite"
    echo "  4) fullstack-python   Python/FastAPI + React/Vite"
    echo "  5) frontend-only      React/Vite"
    echo "  6) backend-only       Rust/Axum"
    echo "  7) contracts-only     Solidity/Foundry"
    echo "  8) custom             Choose components individually"
    echo ""
    read -rp "Select stack [1-8]: " stack_choice

    case "$stack_choice" in
      1) apply_preset "fullstack-web3" ;;
      2) apply_preset "fullstack-web" ;;
      3) apply_preset "fullstack-node" ;;
      4) apply_preset "fullstack-python" ;;
      5) apply_preset "frontend-only" ;;
      6) apply_preset "backend-only" ;;
      7) apply_preset "contracts-only" ;;
      8) interactive_custom_stack ;;
      *) apply_preset "fullstack-web" ;;
    esac

    echo ""

    # Optional features
    echo -e "${BOLD}Optional Features${NC}"

    read -rp "Include mobile app (React Native)? [y/N]: " inc_mobile
    if [[ "$inc_mobile" =~ ^[Yy] ]]; then
      FLAG_HAS_MOBILE=true
    fi

    read -rp "Include blog publishing? [y/N]: " inc_blog
    if [[ "$inc_blog" =~ ^[Yy] ]]; then
      FLAG_HAS_BLOG=true
    fi

    read -rp "Include Slack integration? [y/N]: " inc_slack
    if [[ "$inc_slack" =~ ^[Yy] ]]; then
      FLAG_HAS_SLACK=true
    fi

    read -rp "Include research stage (Stage 0)? [y/N]: " inc_research
    if [[ "$inc_research" =~ ^[Yy] ]]; then
      FLAG_HAS_RESEARCH=true
    fi

    echo ""
  fi

  # Export all TMPL_ and FLAG_ vars for render_template
  export TMPL_PROJECT_NAME TMPL_PROJECT_DESC TMPL_BACKEND_FRAMEWORK TMPL_BACKEND_LANG
  export TMPL_FRONTEND_FRAMEWORK TMPL_CONTRACT_FRAMEWORK TMPL_DEPLOY_FRONTEND
  export TMPL_DEPLOY_BACKEND TMPL_DEPLOY_CONTRACTS TMPL_SESSION_NAME TMPL_TMUX_PATH
  export FLAG_HAS_BACKEND FLAG_HAS_FRONTEND FLAG_HAS_MOBILE FLAG_HAS_CONTRACTS
  export FLAG_BACKEND_RUST FLAG_BACKEND_NODE FLAG_BACKEND_PYTHON FLAG_CONTRACTS_SOLIDITY
  export FLAG_HAS_DEVOPS FLAG_HAS_MARKETING FLAG_HAS_BLOG FLAG_HAS_SLACK FLAG_HAS_RESEARCH

  info "Scaffolding project at $OUT_DIR..."
  echo ""

  # Create directory structure
  mkdir -p "$OUT_DIR"/{.claude/{agents,skills/{common,roles},memory},scripts,docs/{stages,threads},openspec/{specs/{product,architecture},changes,archive}}

  if [ "$FLAG_HAS_FRONTEND" = true ]; then
    mkdir -p "$OUT_DIR/apps/web"
  fi
  if [ "$FLAG_HAS_BACKEND" = true ]; then
    mkdir -p "$OUT_DIR/apps/api"
  fi
  if [ "$FLAG_HAS_MOBILE" = true ]; then
    mkdir -p "$OUT_DIR"/{apps/mobile,packages/shared}
  fi
  if [ "$FLAG_HAS_CONTRACTS" = true ]; then
    mkdir -p "$OUT_DIR/contracts"
  fi
  if [ "$FLAG_HAS_DEVOPS" = true ]; then
    mkdir -p "$OUT_DIR/infra"
  fi
  if [ "$FLAG_HAS_BLOG" = true ]; then
    mkdir -p "$OUT_DIR/content/blog"
  fi

  touch "$OUT_DIR/docs/threads/.gitkeep"

  # Render templates
  info "Rendering templates..."

  render_template "$TEMPLATE_DIR/launcher.sh.tmpl" "$OUT_DIR/launcher.sh"
  render_template "$TEMPLATE_DIR/CLAUDE.md.tmpl" "$OUT_DIR/CLAUDE.md"
  render_template "$TEMPLATE_DIR/settings.json.tmpl" "$OUT_DIR/.claude/settings.json"
  render_template "$TEMPLATE_DIR/status.json.tmpl" "$OUT_DIR/docs/stages/status.json"
  render_template "$TEMPLATE_DIR/config.yaml.tmpl" "$OUT_DIR/openspec/config.yaml"
  render_template "$TEMPLATE_DIR/project.md.tmpl" "$OUT_DIR/openspec/project.md"
  render_template "$TEMPLATE_DIR/quality-gate.sh.tmpl" "$OUT_DIR/scripts/quality-gate.sh"
  render_template "$TEMPLATE_DIR/gitignore.tmpl" "$OUT_DIR/.gitignore"
  render_template "$TEMPLATE_DIR/env.example.tmpl" "$OUT_DIR/.env.example"
  render_template "$TEMPLATE_DIR/global-memory.md.tmpl" "$OUT_DIR/.claude/memory/global.md"

  # Core agents (always)
  info "Rendering agent definitions..."
  render_template "$TEMPLATE_DIR/agents/team-lead.md.tmpl" "$OUT_DIR/.claude/agents/team-lead.md"
  render_template "$TEMPLATE_DIR/agents/pm.md.tmpl" "$OUT_DIR/.claude/agents/pm.md"
  render_template "$TEMPLATE_DIR/agents/architect.md.tmpl" "$OUT_DIR/.claude/agents/architect.md"
  render_template "$TEMPLATE_DIR/agents/qa-engineer.md.tmpl" "$OUT_DIR/.claude/agents/qa-engineer.md"

  # Conditional agents
  [ "$FLAG_HAS_FRONTEND" = true ] && render_template "$TEMPLATE_DIR/agents/frontend-dev.md.tmpl" "$OUT_DIR/.claude/agents/frontend-dev.md"
  [ "$FLAG_HAS_BACKEND" = true ] && render_template "$TEMPLATE_DIR/agents/backend-dev.md.tmpl" "$OUT_DIR/.claude/agents/backend-dev.md"
  [ "$FLAG_HAS_MOBILE" = true ] && render_template "$TEMPLATE_DIR/agents/mobile-dev.md.tmpl" "$OUT_DIR/.claude/agents/mobile-dev.md"
  [ "$FLAG_HAS_CONTRACTS" = true ] && render_template "$TEMPLATE_DIR/agents/smart-contract-dev.md.tmpl" "$OUT_DIR/.claude/agents/smart-contract-dev.md"
  [ "$FLAG_HAS_DEVOPS" = true ] && render_template "$TEMPLATE_DIR/agents/devops.md.tmpl" "$OUT_DIR/.claude/agents/devops.md"
  [ "$FLAG_HAS_MARKETING" = true ] && render_template "$TEMPLATE_DIR/agents/marketing.md.tmpl" "$OUT_DIR/.claude/agents/marketing.md"
  [ "$FLAG_HAS_BLOG" = true ] && render_template "$TEMPLATE_DIR/agents/content-publisher.md.tmpl" "$OUT_DIR/.claude/agents/content-publisher.md"

  # Core role skills (always)
  info "Rendering skills..."
  render_template "$TEMPLATE_DIR/skills/roles/team-lead.md.tmpl" "$OUT_DIR/.claude/skills/roles/team-lead.md"
  render_template "$TEMPLATE_DIR/skills/roles/pm.md.tmpl" "$OUT_DIR/.claude/skills/roles/pm.md"
  render_template "$TEMPLATE_DIR/skills/roles/architect.md.tmpl" "$OUT_DIR/.claude/skills/roles/architect.md"
  render_template "$TEMPLATE_DIR/skills/roles/qa-engineer.md.tmpl" "$OUT_DIR/.claude/skills/roles/qa-engineer.md"

  # Conditional role skills
  [ "$FLAG_HAS_FRONTEND" = true ] && render_template "$TEMPLATE_DIR/skills/roles/frontend-dev.md.tmpl" "$OUT_DIR/.claude/skills/roles/frontend-dev.md"
  [ "$FLAG_HAS_BACKEND" = true ] && render_template "$TEMPLATE_DIR/skills/roles/backend-dev.md.tmpl" "$OUT_DIR/.claude/skills/roles/backend-dev.md"
  [ "$FLAG_HAS_MOBILE" = true ] && render_template "$TEMPLATE_DIR/skills/roles/mobile-dev.md.tmpl" "$OUT_DIR/.claude/skills/roles/mobile-dev.md"
  [ "$FLAG_HAS_CONTRACTS" = true ] && render_template "$TEMPLATE_DIR/skills/roles/smart-contract-dev.md.tmpl" "$OUT_DIR/.claude/skills/roles/smart-contract-dev.md"
  [ "$FLAG_HAS_DEVOPS" = true ] && render_template "$TEMPLATE_DIR/skills/roles/devops.md.tmpl" "$OUT_DIR/.claude/skills/roles/devops.md"
  [ "$FLAG_HAS_MARKETING" = true ] && render_template "$TEMPLATE_DIR/skills/roles/marketing.md.tmpl" "$OUT_DIR/.claude/skills/roles/marketing.md"
  [ "$FLAG_HAS_BLOG" = true ] && render_template "$TEMPLATE_DIR/skills/roles/content-publisher.md.tmpl" "$OUT_DIR/.claude/skills/roles/content-publisher.md"

  # Common skills (verbatim except quality-standards)
  info "Copying common skills..."
  for skill in stage-awareness doc-writer git-workflow team-communication handoff-protocol self-evolution thread-logging; do
    copy_verbatim "$TEMPLATE_DIR/skills/common/${skill}.md" "$OUT_DIR/.claude/skills/common/${skill}.md"
  done
  render_template "$TEMPLATE_DIR/skills/common/quality-standards.md.tmpl" "$OUT_DIR/.claude/skills/common/quality-standards.md"

  # Scripts (verbatim)
  info "Copying scripts..."
  copy_verbatim "$TEMPLATE_DIR/scripts/thread-logger.sh" "$OUT_DIR/scripts/thread-logger.sh"
  copy_verbatim "$TEMPLATE_DIR/scripts/thread-monitor.sh" "$OUT_DIR/scripts/thread-monitor.sh"
  copy_verbatim "$TEMPLATE_DIR/scripts/slack-notify.sh" "$OUT_DIR/scripts/slack-notify.sh"

  # Make scripts executable
  chmod +x "$OUT_DIR/launcher.sh"
  chmod +x "$OUT_DIR/scripts/"*.sh

  # Initialize git
  info "Initializing git repository..."
  (cd "$OUT_DIR" && git init -q && git add -A && git commit -q -m "Initial scaffold from agent-team CLI")

  echo ""
  success "Project scaffolded at $OUT_DIR"
  echo ""
  echo "Next steps:"
  echo "  cd $OUT_DIR"
  echo "  ./launcher.sh \"your product direction\""
  echo ""
}

# Detect tmux path with OS-aware fallback
detect_tmux_path() {
  local tmux_path
  tmux_path="$(command -v tmux 2>/dev/null)"
  if [ -n "$tmux_path" ]; then
    echo "$tmux_path"
  elif [ "$(uname -s)" = "Darwin" ]; then
    echo "/opt/homebrew/bin/tmux"
  else
    echo "/usr/bin/tmux"
  fi
}

interactive_custom_stack() {
  echo ""
  echo "Backend framework:"
  echo "  1) Rust/Axum"
  echo "  2) Node/Express"
  echo "  3) Python/FastAPI"
  echo "  4) None"
  read -rp "Select [1-4]: " be_choice

  case "$be_choice" in
    1)
      TMPL_BACKEND_FRAMEWORK="axum"
      TMPL_BACKEND_LANG="rust"
      FLAG_HAS_BACKEND=true
      FLAG_BACKEND_RUST=true
      FLAG_BACKEND_NODE=false
      FLAG_BACKEND_PYTHON=false
      ;;
    2)
      TMPL_BACKEND_FRAMEWORK="express"
      TMPL_BACKEND_LANG="typescript"
      FLAG_HAS_BACKEND=true
      FLAG_BACKEND_RUST=false
      FLAG_BACKEND_NODE=true
      FLAG_BACKEND_PYTHON=false
      ;;
    3)
      TMPL_BACKEND_FRAMEWORK="fastapi"
      TMPL_BACKEND_LANG="python"
      FLAG_HAS_BACKEND=true
      FLAG_BACKEND_RUST=false
      FLAG_BACKEND_NODE=false
      FLAG_BACKEND_PYTHON=true
      ;;
    *)
      TMPL_BACKEND_FRAMEWORK=""
      TMPL_BACKEND_LANG=""
      FLAG_HAS_BACKEND=false
      FLAG_BACKEND_RUST=false
      FLAG_BACKEND_NODE=false
      FLAG_BACKEND_PYTHON=false
      ;;
  esac

  echo ""
  echo "Frontend:"
  echo "  1) React/Vite"
  echo "  2) None"
  read -rp "Select [1-2]: " fe_choice

  case "$fe_choice" in
    1)
      TMPL_FRONTEND_FRAMEWORK="react"
      FLAG_HAS_FRONTEND=true
      ;;
    *)
      TMPL_FRONTEND_FRAMEWORK=""
      FLAG_HAS_FRONTEND=false
      ;;
  esac

  echo ""
  echo "Smart contracts:"
  echo "  1) Solidity/Foundry"
  echo "  2) None"
  read -rp "Select [1-2]: " sc_choice

  case "$sc_choice" in
    1)
      TMPL_CONTRACT_FRAMEWORK="foundry"
      FLAG_HAS_CONTRACTS=true
      FLAG_CONTRACTS_SOLIDITY=true
      ;;
    *)
      TMPL_CONTRACT_FRAMEWORK=""
      FLAG_HAS_CONTRACTS=false
      FLAG_CONTRACTS_SOLIDITY=false
      ;;
  esac

  # Deploy targets
  TMPL_DEPLOY_FRONTEND=""
  TMPL_DEPLOY_BACKEND=""
  TMPL_DEPLOY_CONTRACTS=""

  if [ "$FLAG_HAS_FRONTEND" = true ]; then
    echo ""
    echo "Frontend deploy:"
    echo "  1) Cloudflare Pages"
    echo "  2) Vercel"
    echo "  3) IPFS"
    read -rp "Select [1-3]: " fe_deploy
    case "$fe_deploy" in
      1) TMPL_DEPLOY_FRONTEND="cloudflare" ;;
      2) TMPL_DEPLOY_FRONTEND="vercel" ;;
      3) TMPL_DEPLOY_FRONTEND="ipfs" ;;
      *) TMPL_DEPLOY_FRONTEND="cloudflare" ;;
    esac
  fi

  if [ "$FLAG_HAS_BACKEND" = true ]; then
    echo ""
    echo "Backend deploy:"
    echo "  1) Serverless"
    echo "  2) Docker"
    read -rp "Select [1-2]: " be_deploy
    case "$be_deploy" in
      1) TMPL_DEPLOY_BACKEND="serverless" ;;
      2) TMPL_DEPLOY_BACKEND="docker" ;;
      *) TMPL_DEPLOY_BACKEND="serverless" ;;
    esac
  fi

  if [ "$FLAG_HAS_CONTRACTS" = true ]; then
    TMPL_DEPLOY_CONTRACTS="evm"
  fi

  # DevOps if deploy targets exist
  if [ "$FLAG_HAS_BACKEND" = true ] || [ "$FLAG_HAS_CONTRACTS" = true ]; then
    FLAG_HAS_DEVOPS=true
  else
    FLAG_HAS_DEVOPS=false
  fi

  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false

  # Export all
  export TMPL_PROJECT_NAME TMPL_PROJECT_DESC TMPL_BACKEND_FRAMEWORK TMPL_BACKEND_LANG
  export TMPL_FRONTEND_FRAMEWORK TMPL_CONTRACT_FRAMEWORK TMPL_DEPLOY_FRONTEND
  export TMPL_DEPLOY_BACKEND TMPL_DEPLOY_CONTRACTS TMPL_SESSION_NAME TMPL_TMUX_PATH
  export FLAG_HAS_BACKEND FLAG_HAS_FRONTEND FLAG_HAS_MOBILE FLAG_HAS_CONTRACTS
  export FLAG_BACKEND_RUST FLAG_BACKEND_NODE FLAG_BACKEND_PYTHON FLAG_CONTRACTS_SOLIDITY
  export FLAG_HAS_DEVOPS FLAG_HAS_MARKETING FLAG_HAS_BLOG FLAG_HAS_SLACK FLAG_HAS_RESEARCH
}
