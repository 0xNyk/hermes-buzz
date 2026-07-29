#!/usr/bin/env bash
# Guided, non-secret setup for hermes-buzz.
# Writes .env from .env.example when missing; never prints private keys.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

die() { echo "error: $*" >&2; exit 1; }
info() { echo "→ $*"; }
ok() { echo "  ok: $*"; }
warn() { echo "  warn: $*" >&2; }

echo "hermes-buzz — onboard"
echo "Working directory: $ROOT"
echo

need_cmd() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1 found ($(command -v "$1"))"
    return 0
  fi
  warn "$1 not on PATH"
  return 1
}

info "Checking tools"
need_cmd hermes || true
if command -v hermes-acp >/dev/null 2>&1; then
  ok "hermes-acp found"
elif command -v hermes >/dev/null 2>&1; then
  warn "hermes-acp missing — Desktop expects hermes-acp; headless can use BUZZ_ACP_AGENT_COMMAND=hermes and BUZZ_ACP_AGENT_ARGS=acp"
else
  warn "Install Hermes from https://hermes-agent.nousresearch.com/"
fi
need_cmd buzz-acp || warn "Build buzz-acp from https://github.com/block/buzz (cargo build --release -p buzz-acp)"
need_cmd buzz || warn "Build buzz CLI from block/buzz (cargo build --release -p buzz-cli)"
need_cmd buzz-admin || warn "Optional for keygen: cargo build --release -p buzz-admin"

if command -v hermes >/dev/null 2>&1; then
  if hermes acp --check >/dev/null 2>&1; then
    ok "hermes acp --check"
  else
    warn "hermes acp --check failed — install ACP deps (hermes-agent[acp])"
  fi
fi

echo

if [[ -f .env ]]; then
  info ".env already exists — leaving it untouched"
else
  [[ -f .env.example ]] || die ".env.example missing"
  cp .env.example .env
  ok "created .env from .env.example"
fi

if [[ ! -f buzz-acp.toml && -f buzz-acp.toml.example ]]; then
  cp buzz-acp.toml.example buzz-acp.toml
  ok "created buzz-acp.toml from example (optional filters)"
fi

if [[ -t 0 ]]; then
  echo
  info "Optional prompts (Enter keeps current .env value)"
  current_relay="$(grep -E '^BUZZ_RELAY_URL=' .env | head -1 | cut -d= -f2- || true)"
  read -r -p "Relay WebSocket URL [${current_relay:-ws://localhost:3000}]: " relay_in || true
  if [[ -n "${relay_in:-}" ]]; then
    if grep -qE '^BUZZ_RELAY_URL=' .env; then
      tmp="$(mktemp)"
      sed "s|^BUZZ_RELAY_URL=.*|BUZZ_RELAY_URL=${relay_in}|" .env >"$tmp"
      mv "$tmp" .env
    else
      echo "BUZZ_RELAY_URL=${relay_in}" >>.env
    fi
    ok "BUZZ_RELAY_URL set"
  fi

  if grep -qE '^BUZZ_PRIVATE_KEY=CHANGE_ME' .env 2>/dev/null || ! grep -qE '^BUZZ_PRIVATE_KEY=.' .env; then
    echo
    echo "Agent key still needs a real secret."
    if command -v buzz-admin >/dev/null 2>&1; then
      echo "Run:  buzz-admin generate-key"
      echo "Then paste the secret into BUZZ_PRIVATE_KEY in .env (do not commit)."
    else
      echo "Install buzz-admin from block/buzz, run generate-key, put the secret in BUZZ_PRIVATE_KEY."
    fi
  else
    ok "BUZZ_PRIVATE_KEY looks set (value not shown)"
  fi
else
  info "Non-interactive shell — edit .env manually"
fi

echo
info "Next steps"
cat <<'EOF'
  1. Put a real agent secret in .env (BUZZ_PRIVATE_KEY)
  2. Admit the agent pubkey on closed relays (buzz-admin add-member)
  3. Set BUZZ_ACP_AGENT_OWNER for owner-only mode
  4. ./scripts/doctor.sh
  5. ./scripts/run.sh

Full checklist: ONBOARDING.md
EOF
