#!/usr/bin/env bash
# Start buzz-acp with Hermes as the ACP backend, loading .env from this kit.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "error: .env missing. Run ./scripts/onboard.sh or copy .env.example" >&2
  exit 1
fi

while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
  if [[ "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; then
    key="${line%%=*}"
    val="${line#*=}"
    if [[ "$val" =~ ^\".*\"$ ]]; then val="${val:1:${#val}-2}"; fi
    if [[ "$val" =~ ^\'.*\'$ ]]; then val="${val:1:${#val}-2}"; fi
    export "${key}=${val}"
  fi
done < .env

if [[ -z "${BUZZ_PRIVATE_KEY:-}" || "${BUZZ_PRIVATE_KEY}" == CHANGE_ME* ]]; then
  echo "error: set BUZZ_PRIVATE_KEY in .env to a real agent secret" >&2
  exit 1
fi

: "${BUZZ_RELAY_URL:=ws://localhost:3000}"
: "${BUZZ_ACP_AGENT_COMMAND:=hermes-acp}"
export BUZZ_ACP_AGENT_COMMAND
export BUZZ_RELAY_URL
export BUZZ_PRIVATE_KEY

if ! command -v buzz-acp >/dev/null 2>&1; then
  echo "error: buzz-acp not on PATH (build from https://github.com/block/buzz)" >&2
  exit 1
fi

if [[ "${BUZZ_ACP_AGENT_COMMAND}" == "hermes-acp" ]] && ! command -v hermes-acp >/dev/null 2>&1; then
  if command -v hermes >/dev/null 2>&1; then
    echo "note: hermes-acp not found; falling back to 'hermes acp'" >&2
    export BUZZ_ACP_AGENT_COMMAND=hermes
    export BUZZ_ACP_AGENT_ARGS=acp
  else
    echo "error: hermes-acp / hermes not on PATH" >&2
    exit 1
  fi
fi

if [[ -z "${BUZZ_ACP_SYSTEM_PROMPT_FILE:-}" && -f prompts/system.md ]]; then
  export BUZZ_ACP_SYSTEM_PROMPT_FILE="$ROOT/prompts/system.md"
fi
if [[ -z "${BUZZ_ACP_TEAM_INSTRUCTIONS:-}" && -f prompts/team-instructions.md ]]; then
  BUZZ_ACP_TEAM_INSTRUCTIONS="$(cat "$ROOT/prompts/team-instructions.md")"
  export BUZZ_ACP_TEAM_INSTRUCTIONS
fi
if [[ -n "${BUZZ_ACP_HEARTBEAT_INTERVAL:-}" && "${BUZZ_ACP_HEARTBEAT_INTERVAL}" != "0" ]]; then
  if [[ -z "${BUZZ_ACP_HEARTBEAT_PROMPT_FILE:-}" && -z "${BUZZ_ACP_HEARTBEAT_PROMPT:-}" && -f prompts/heartbeat.md ]]; then
    export BUZZ_ACP_HEARTBEAT_PROMPT_FILE="$ROOT/prompts/heartbeat.md"
  fi
fi
if [[ -z "${BUZZ_ACP_CONFIG:-}" && -f buzz-acp.toml ]]; then
  export BUZZ_ACP_CONFIG="$ROOT/buzz-acp.toml"
elif [[ -n "${BUZZ_ACP_CONFIG:-}" && "${BUZZ_ACP_CONFIG}" != /* ]]; then
  export BUZZ_ACP_CONFIG="$ROOT/${BUZZ_ACP_CONFIG#./}"
fi

echo "Starting buzz-acp"
echo "  relay:  $BUZZ_RELAY_URL"
echo "  agent:  $BUZZ_ACP_AGENT_COMMAND ${BUZZ_ACP_AGENT_ARGS:-}"
echo "  respond-to: ${BUZZ_ACP_RESPOND_TO:-owner-only}"
echo

exec buzz-acp "$@"
