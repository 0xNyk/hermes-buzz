#!/usr/bin/env bash
# Read-only health checks for hermes-buzz.
# Exit 0 if required checks pass; 1 if anything critical fails.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

pass=0
fail=0
warn=0

ok() { echo "  [ok]   $*"; pass=$((pass + 1)); }
bad() { echo "  [FAIL] $*" >&2; fail=$((fail + 1)); }
soft() { echo "  [warn] $*" >&2; warn=$((warn + 1)); }

echo "hermes-buzz doctor"
echo "Root: $ROOT"
echo

echo "== PATH tools =="
if command -v hermes-acp >/dev/null 2>&1; then
  ok "hermes-acp → $(command -v hermes-acp)"
elif command -v hermes >/dev/null 2>&1; then
  soft "hermes-acp missing; hermes present — set BUZZ_ACP_AGENT_COMMAND=hermes and BUZZ_ACP_AGENT_ARGS=acp"
else
  bad "neither hermes-acp nor hermes on PATH"
fi

if command -v hermes >/dev/null 2>&1; then
  if hermes acp --check >/dev/null 2>&1; then
    ok "hermes acp --check"
  else
    soft "hermes acp --check failed"
  fi
fi

if command -v buzz-acp >/dev/null 2>&1; then
  ok "buzz-acp → $(command -v buzz-acp)"
else
  bad "buzz-acp not on PATH (build from https://github.com/block/buzz)"
fi

if command -v buzz >/dev/null 2>&1; then
  ok "buzz CLI → $(command -v buzz)"
else
  soft "buzz CLI not on PATH (needed for agent tool calls)"
fi

echo
echo "== Config files =="
if [[ -f .env ]]; then
  ok ".env present"
else
  bad ".env missing — copy .env.example or run ./scripts/onboard.sh"
fi

if [[ -f buzz-acp.toml ]]; then
  ok "buzz-acp.toml present"
else
  soft "buzz-acp.toml absent (optional; example available)"
fi

for f in prompts/system.md prompts/team-instructions.md prompts/heartbeat.md; do
  if [[ -f "$f" ]]; then
    ok "$f"
  else
    soft "$f missing"
  fi
done

echo
echo "== .env shape (values redacted) =="
if [[ -f .env ]]; then
  get_var() {
    local key="$1"
    local line
    line="$(grep -E "^${key}=" .env | head -1 || true)"
    if [[ -z "$line" ]]; then
      echo ""
      return
    fi
    echo "${line#*=}"
  }

  relay="$(get_var BUZZ_RELAY_URL)"
  key="$(get_var BUZZ_PRIVATE_KEY)"
  cmd="$(get_var BUZZ_ACP_AGENT_COMMAND)"
  args="$(get_var BUZZ_ACP_AGENT_ARGS)"
  respond="$(get_var BUZZ_ACP_RESPOND_TO)"
  owner="$(get_var BUZZ_ACP_AGENT_OWNER)"

  if [[ -n "$relay" && "$relay" != CHANGE_ME* ]]; then
    ok "BUZZ_RELAY_URL set (${relay})"
  else
    bad "BUZZ_RELAY_URL missing or placeholder"
  fi

  if [[ -n "$key" && "$key" != CHANGE_ME* && "$key" != CHANGE_ME_AGENT_SECRET ]]; then
    ok "BUZZ_PRIVATE_KEY set (redacted, len=${#key})"
  else
    bad "BUZZ_PRIVATE_KEY missing or still CHANGE_ME"
  fi

  cmd="${cmd:-hermes-acp}"
  ok "BUZZ_ACP_AGENT_COMMAND=${cmd}"
  if [[ -n "${args}" ]]; then
    ok "BUZZ_ACP_AGENT_ARGS=${args}"
  else
    ok "BUZZ_ACP_AGENT_ARGS empty (expected for hermes-acp)"
  fi

  respond="${respond:-owner-only}"
  ok "BUZZ_ACP_RESPOND_TO=${respond}"
  if [[ "$respond" == "owner-only" ]]; then
    if [[ -n "$owner" && "$owner" != CHANGE_ME* ]]; then
      ok "BUZZ_ACP_AGENT_OWNER set (redacted)"
    else
      soft "owner-only without BUZZ_ACP_AGENT_OWNER — inbound events will be dropped until owner is set"
    fi
  fi
fi

echo
echo "== Summary: ${pass} ok, ${warn} warn, ${fail} fail =="
if [[ "$fail" -gt 0 ]]; then
  exit 1
fi
exit 0
