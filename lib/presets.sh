#!/usr/bin/env bash
# Tech stack presets for agent-team CLI

list_presets() {
  echo -e "${BOLD}Available presets:${NC}"
  echo ""
  echo "  fullstack-web3     Rust/Axum + React/Vite + Solidity/Foundry + IPFS/Serverless/EVM"
  echo "  fullstack-web      Rust/Axum + React/Vite + Cloudflare/Serverless"
  echo "  fullstack-node     Node/Express + React/Vite + Vercel/Serverless"
  echo "  fullstack-python   Python/FastAPI + React/Vite + Vercel/Docker"
  echo "  frontend-only      React/Vite + Cloudflare/Vercel"
  echo "  backend-only       Rust/Axum + Serverless/Docker"
  echo "  contracts-only     Solidity/Foundry + EVM"
}

apply_preset() {
  local preset="$1"
  case "$preset" in
    fullstack-web3)   preset_fullstack_web3 ;;
    fullstack-web)    preset_fullstack_web ;;
    fullstack-node)   preset_fullstack_node ;;
    fullstack-python) preset_fullstack_python ;;
    frontend-only)    preset_frontend_only ;;
    backend-only)     preset_backend_only ;;
    contracts-only)   preset_contracts_only ;;
    *)
      echo "Unknown preset: $preset" >&2
      list_presets >&2
      return 1
      ;;
  esac
  export TMPL_PROJECT_NAME TMPL_PROJECT_DESC TMPL_BACKEND_FRAMEWORK TMPL_BACKEND_LANG
  export TMPL_FRONTEND_FRAMEWORK TMPL_CONTRACT_FRAMEWORK TMPL_DEPLOY_FRONTEND
  export TMPL_DEPLOY_BACKEND TMPL_DEPLOY_CONTRACTS TMPL_SESSION_NAME TMPL_TMUX_PATH
  export FLAG_HAS_BACKEND FLAG_HAS_FRONTEND FLAG_HAS_MOBILE FLAG_HAS_CONTRACTS
  export FLAG_BACKEND_RUST FLAG_BACKEND_NODE FLAG_BACKEND_PYTHON FLAG_CONTRACTS_SOLIDITY
  export FLAG_HAS_DEVOPS FLAG_HAS_MARKETING FLAG_HAS_BLOG FLAG_HAS_SLACK FLAG_HAS_RESEARCH
}

preset_fullstack_web3() {
  TMPL_BACKEND_FRAMEWORK="axum"
  TMPL_BACKEND_LANG="rust"
  TMPL_FRONTEND_FRAMEWORK="react"
  TMPL_CONTRACT_FRAMEWORK="foundry"
  TMPL_DEPLOY_FRONTEND="ipfs"
  TMPL_DEPLOY_BACKEND="serverless"
  TMPL_DEPLOY_CONTRACTS="evm"
  FLAG_HAS_BACKEND=true
  FLAG_HAS_FRONTEND=true
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=true
  FLAG_BACKEND_RUST=true
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=true
  FLAG_HAS_DEVOPS=true
  FLAG_HAS_MARKETING=true
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=true
}

preset_fullstack_web() {
  TMPL_BACKEND_FRAMEWORK="axum"
  TMPL_BACKEND_LANG="rust"
  TMPL_FRONTEND_FRAMEWORK="react"
  TMPL_CONTRACT_FRAMEWORK=""
  TMPL_DEPLOY_FRONTEND="cloudflare"
  TMPL_DEPLOY_BACKEND="serverless"
  TMPL_DEPLOY_CONTRACTS=""
  FLAG_HAS_BACKEND=true
  FLAG_HAS_FRONTEND=true
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=false
  FLAG_BACKEND_RUST=true
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=false
  FLAG_HAS_DEVOPS=true
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}

preset_fullstack_node() {
  TMPL_BACKEND_FRAMEWORK="express"
  TMPL_BACKEND_LANG="typescript"
  TMPL_FRONTEND_FRAMEWORK="react"
  TMPL_CONTRACT_FRAMEWORK=""
  TMPL_DEPLOY_FRONTEND="vercel"
  TMPL_DEPLOY_BACKEND="serverless"
  TMPL_DEPLOY_CONTRACTS=""
  FLAG_HAS_BACKEND=true
  FLAG_HAS_FRONTEND=true
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=false
  FLAG_BACKEND_RUST=false
  FLAG_BACKEND_NODE=true
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=false
  FLAG_HAS_DEVOPS=true
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}

preset_fullstack_python() {
  TMPL_BACKEND_FRAMEWORK="fastapi"
  TMPL_BACKEND_LANG="python"
  TMPL_FRONTEND_FRAMEWORK="react"
  TMPL_CONTRACT_FRAMEWORK=""
  TMPL_DEPLOY_FRONTEND="vercel"
  TMPL_DEPLOY_BACKEND="docker"
  TMPL_DEPLOY_CONTRACTS=""
  FLAG_HAS_BACKEND=true
  FLAG_HAS_FRONTEND=true
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=false
  FLAG_BACKEND_RUST=false
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=true
  FLAG_CONTRACTS_SOLIDITY=false
  FLAG_HAS_DEVOPS=true
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}

preset_frontend_only() {
  TMPL_BACKEND_FRAMEWORK=""
  TMPL_BACKEND_LANG=""
  TMPL_FRONTEND_FRAMEWORK="react"
  TMPL_CONTRACT_FRAMEWORK=""
  TMPL_DEPLOY_FRONTEND="cloudflare"
  TMPL_DEPLOY_BACKEND=""
  TMPL_DEPLOY_CONTRACTS=""
  FLAG_HAS_BACKEND=false
  FLAG_HAS_FRONTEND=true
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=false
  FLAG_BACKEND_RUST=false
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=false
  FLAG_HAS_DEVOPS=false
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}

preset_backend_only() {
  TMPL_BACKEND_FRAMEWORK="axum"
  TMPL_BACKEND_LANG="rust"
  TMPL_FRONTEND_FRAMEWORK=""
  TMPL_CONTRACT_FRAMEWORK=""
  TMPL_DEPLOY_FRONTEND=""
  TMPL_DEPLOY_BACKEND="serverless"
  TMPL_DEPLOY_CONTRACTS=""
  FLAG_HAS_BACKEND=true
  FLAG_HAS_FRONTEND=false
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=false
  FLAG_BACKEND_RUST=true
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=false
  FLAG_HAS_DEVOPS=true
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}

preset_contracts_only() {
  TMPL_BACKEND_FRAMEWORK=""
  TMPL_BACKEND_LANG=""
  TMPL_FRONTEND_FRAMEWORK=""
  TMPL_CONTRACT_FRAMEWORK="foundry"
  TMPL_DEPLOY_FRONTEND=""
  TMPL_DEPLOY_BACKEND=""
  TMPL_DEPLOY_CONTRACTS="evm"
  FLAG_HAS_BACKEND=false
  FLAG_HAS_FRONTEND=false
  FLAG_HAS_MOBILE=false
  FLAG_HAS_CONTRACTS=true
  FLAG_BACKEND_RUST=false
  FLAG_BACKEND_NODE=false
  FLAG_BACKEND_PYTHON=false
  FLAG_CONTRACTS_SOLIDITY=true
  FLAG_HAS_DEVOPS=false
  FLAG_HAS_MARKETING=false
  FLAG_HAS_BLOG=false
  FLAG_HAS_SLACK=false
  FLAG_HAS_RESEARCH=false
}
