# agent-team

Scaffold autonomous AI agent team projects. Generates a complete project structure with Claude Code agents, tmux orchestration, OpenSpec specs, and role-based skills — ready to take a product direction and ship it.

## Prerequisites

- **bash** 3+
- **python3**
- **git**
- **tmux** (to run scaffolded projects)

## Installation

```bash
git clone <repo-url> ~/agent-team
cd ~/agent-team
bash install.sh
```

The installer creates a symlink in `~/.local/bin` (or `/usr/local/bin`) so `agent-team` is available globally.

To uninstall, remove the symlink printed at the end of install.

## Quick Start

```bash
agent-team init my-project --preset fullstack-web
cd my-project
./launcher.sh "build a task management app"
```

## Usage

```
agent-team init <directory> [--preset <name>]   Create a new project
agent-team validate <directory>                 Validate a scaffolded project
agent-team preset list                          List available presets
```

## Presets

| Preset | Stack | Deploy |
|--------|-------|--------|
| `fullstack-web3` | Rust/Axum + React/Vite + Solidity/Foundry | IPFS + Serverless + EVM |
| `fullstack-web` | Rust/Axum + React/Vite | Cloudflare + Serverless |
| `fullstack-node` | Node/Express + React/Vite | Vercel + Serverless |
| `fullstack-python` | Python/FastAPI + React/Vite | Vercel + Docker |
| `frontend-only` | React/Vite | Cloudflare |
| `backend-only` | Rust/Axum | Serverless |
| `contracts-only` | Solidity/Foundry | EVM |

## Interactive Mode

Run without `--preset` for an interactive setup:

```bash
agent-team init my-project
```

You'll be prompted to choose:
1. **Project name and description**
2. **Tech stack** (select a preset or build custom)
3. **Optional features**: mobile (React Native), blog publishing, Slack integration, research stage

## Generated Project Structure

```
my-project/
  .claude/
    agents/           # Agent definitions (team-lead, pm, architect, etc.)
    skills/
      common/         # Shared skills (git-workflow, communication, etc.)
      roles/          # Role-specific skills
    memory/           # Agent memory files
    settings.json     # Claude Code settings
  scripts/            # Quality gate, thread logger, monitoring
  docs/
    stages/           # Stage status tracking
    threads/          # Thread logs
  openspec/           # Specs (source of truth)
    specs/
      product/        # Product specs
      architecture/   # Architecture specs
    changes/          # Change proposals
  apps/               # Application code (web, api, mobile)
  contracts/          # Smart contracts (if selected)
  infra/              # Deployment configs (if selected)
  launcher.sh         # Tmux orchestration entry point
  CLAUDE.md           # Project instructions
```

## Validation

After scaffolding, verify the project:

```bash
agent-team validate my-project
```

Checks: core files, JSON validity, executable permissions, agent/skill consistency, no unresolved template markers.

## License

MIT
