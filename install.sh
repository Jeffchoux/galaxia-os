#!/usr/bin/env bash
#
# Galaxia OS — community edition installer.
#
# Idempotent: re-running never clobbers existing files or state.
# Privileges: none required; sudo is never used. If Docker on your host
# requires root, first add your user to the 'docker' group (see docs/ARCHITECTURE.md).
#
# Usage:
#   ./install.sh                 # MODE=gateway (default): prepare .env, start gateway
#   MODE=dev ./install.sh        # cockpit development prerequisites (Node >= 20)
#
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

MODE="${MODE:-gateway}"

info() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m  ok\033[0m  %s\n' "$*"; }
warn() { printf '\033[33m warn\033[0m  %s\n' "$*"; }
die()  { printf '\033[31m fail\033[0m  %s\n' "$*" >&2; exit 1; }

docker_ok() {
  command -v docker >/dev/null 2>&1 || return 1
  docker compose version >/dev/null 2>&1
}

node_major() {
  command -v node >/dev/null 2>&1 || { printf '0'; return; }
  node -p 'parseInt(process.versions.node, 10) || 0' 2>/dev/null || printf '0'
}

info "Galaxia OS installer — mode: ${MODE}"

# --- prerequisites -------------------------------------------------------------

if docker_ok; then
  ok "Docker + compose plugin detected ($(docker --version | cut -d, -f1))"
else
  warn "Docker + compose plugin not detected"
fi

NODE_MAJOR="$(node_major)"
if (( NODE_MAJOR >= 20 )); then
  ok "Node.js >= 20 detected ($(node --version))"
else
  warn "Node.js >= 20 not found (only needed for cockpit development)"
fi

# --- .env ----------------------------------------------------------------------

if [[ -f .env ]]; then
  ok ".env already present — left untouched"
else
  cp .env.example .env
  ok ".env created from .env.example"
fi

if ! grep -q '^LITELLM_MASTER_KEY=..*' .env; then
  warn "LITELLM_MASTER_KEY is empty in .env — set it before starting the stack."
fi

# --- mode dispatch ---------------------------------------------------------------

case "$MODE" in
  gateway)
    docker_ok || die "MODE=gateway requires Docker with the compose plugin (see README)."
    if [[ ! -f gateway/litellm-config.yaml ]]; then
      cp gateway/litellm-config.yaml.example gateway/litellm-config.yaml
      ok "gateway/litellm-config.yaml created from example"
    else
      ok "gateway/litellm-config.yaml already present — left untouched"
    fi

    info "starting the gateway stack..."
    docker compose up -d
    docker compose ps

    cat <<'EOF'

Next steps
----------
1. Edit .env and fill the keys you intend to use (free tiers need no card):
     LITELLM_MASTER_KEY, GROQ_API_KEY, NVIDIA_API_KEY, GEMINI_API_KEY,
     CEREBRAS_API_KEY, MISTRAL_API_KEY, OPENROUTER_API_KEY, ...
2. Apply changes (idempotent):
     docker compose up -d
3. Probe every configured endpoint (status + latency):
     ./scripts/doctor.sh
4. Smoke-test the OpenAI-compatible endpoint:
     curl -s http://127.0.0.1:4000/v1/models \
       -H "Authorization: Bearer $(grep '^LITELLM_MASTER_KEY=' .env | cut -d= -f2-)"
5. Optional usage/budget database (pgvector):
     docker compose --profile db up -d

Everything binds to 127.0.0.1 only. To expose anything publicly, read
docs/ARCHITECTURE.md (reverse proxy + authentication) first.
EOF
    ;;
  dev)
    (( NODE_MAJOR >= 20 )) || die "MODE=dev requires Node.js >= 20."
    ok "ready for cockpit development"
    cat <<'EOF'

Next steps
----------
- npm install (once the cockpit workspace lands in the community edition)
- Local gateway for development: MODE=gateway ./install.sh (Docker required)
- Docs: docs/ARCHITECTURE.md, docs/HARNESSES.md
EOF
    ;;
  *)
    die "unknown MODE='$MODE' (expected: gateway | dev)"
    ;;
esac
