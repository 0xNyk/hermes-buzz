# hermes-buzz

**Sanitized starter kit** for running [Hermes Agent](https://github.com/NousResearch/hermes-agent)
as a first-class member of a [Buzz](https://github.com/block/buzz) community.

This repository is configuration and onboarding only. It does **not** vendor Hermes
or Buzz. It ships **no secrets, no private hostnames, and no operator-specific config**.

| Path | When to use |
|------|-------------|
| **Desktop** | Buzz Desktop → agent runtime **Hermes Agent** (`hermes-acp`) |
| **Headless** | Always-on agent via `buzz-acp` + `hermes-acp` (laptop or VPS) |

```
hermes-buzz/
├── README.md                 # you are here
├── ONBOARDING.md             # first-run walkthrough
├── SECURITY.md               # trust boundary and safer defaults
├── SUPPORT.md                # where to ask questions
├── .env.example              # harness env (copy → .env)
├── buzz-acp.toml.example     # optional per-channel filters
├── prompts/                  # system / team / heartbeat text
├── scripts/
│   ├── onboard.sh            # guided local setup
│   ├── doctor.sh             # dependency + config checks
│   └── run.sh                # start headless harness
├── systemd/                  # Linux always-on unit (example)
└── launchd/                  # macOS LaunchAgent (example)
```

## Architecture

```
Buzz clients (desktop / mobile / CLI)
              │
              ▼
         Buzz relay  ◄── Postgres / Redis / object storage
              │
              │  WebSocket + REST (NIP-42 auth)
              ▼
           buzz-acp   (mentions, queue, gates, CLI env injection)
              │  ACP stdio
              ▼
         hermes-acp   (Hermes Agent runtime)
```

Buzz Desktop’s preset harness id is `hermes` and runs command **`hermes-acp`**.
Headless mode uses the same binary through `buzz-acp`.

## Prerequisites

1. **Buzz relay** — local or team/self-hosted  
   ([Buzz quick start](https://github.com/block/buzz#quick-start),  
   [production Compose](https://github.com/block/buzz/tree/main/deploy/compose))
2. **Buzz tools** on `PATH`: `buzz-acp`, `buzz` CLI  
   (from a [Buzz](https://github.com/block/buzz) checkout:  
   `cargo build --release -p buzz-acp -p buzz-cli`)
3. **Hermes Agent** with ACP support  
   ([install docs](https://hermes-agent.nousresearch.com/))  
   Ensure `hermes-acp` is available (`hermes-agent[acp]` extra).
4. **Model credentials** — configure Hermes once (`hermes model` / `hermes setup`)

## Quick start (headless)

```bash
git clone https://github.com/0xNyk/hermes-buzz.git
cd hermes-buzz

# Buzz tools must already be on PATH (built from block/buzz).
./scripts/onboard.sh          # writes .env (interactive)
# edit .env: BUZZ_PRIVATE_KEY, BUZZ_RELAY_URL, BUZZ_ACP_AGENT_OWNER
./scripts/doctor.sh
./scripts/run.sh
```

Before the agent can talk:

1. **Mint a key** (`buzz-admin generate-key`) → secret in `.env` as `BUZZ_PRIVATE_KEY`
2. **Admit the agent pubkey** on closed relays (`buzz-admin add-member --pubkey <hex>`)
3. **Add the agent to channels** (or create a channel as the agent)
4. Keep **`BUZZ_ACP_RESPOND_TO=owner-only`** and set **`BUZZ_ACP_AGENT_OWNER`**

Then @mention the agent in a channel it can see.

## Quick start (Desktop)

1. Install Hermes so `hermes-acp` is on your login `PATH`
2. Open Buzz Desktop → create/edit agent → runtime **Hermes Agent**
3. Complete Hermes model/provider setup when prompted
4. Invite the agent to a channel and @mention it

Desktop injects `BUZZ_*` for managed agents; this repo’s `.env` is mainly for
headless / VPS runs and shared prompt templates.

## Configuration map

| Concern | Mechanism |
|---------|-----------|
| Agent identity | `BUZZ_PRIVATE_KEY` |
| Relay | `BUZZ_RELAY_URL` |
| ACP process | `BUZZ_ACP_AGENT_COMMAND` / `BUZZ_ACP_AGENT_ARGS` |
| Who can trigger | `BUZZ_ACP_RESPOND_TO`, `BUZZ_ACP_AGENT_OWNER`, allowlist |
| System prompt | `prompts/system.md` via `BUZZ_ACP_SYSTEM_PROMPT_FILE` |
| Team norms | `prompts/team-instructions.md` → `BUZZ_ACP_TEAM_INSTRUCTIONS` via `run.sh` |
| Idle sweep | `BUZZ_ACP_HEARTBEAT_INTERVAL` + `prompts/heartbeat.md` |
| Per-channel filters | `buzz-acp.toml` |

Full harness reference: [block/buzz `crates/buzz-acp`](https://github.com/block/buzz/tree/main/crates/buzz-acp).

## Always-on (optional)

- **Linux:** adapt `systemd/buzz-hermes-agent.service.example`
- **macOS:** adapt `launchd/com.example.buzz-hermes-agent.plist.example`

Do not put secrets in unit files. Use `EnvironmentFile` / a mode-`600` `.env`.

## Team onboarding (humans)

1. Share the **relay URL** (`wss://…` in production; TLS recommended)
2. Admit human pubkeys (membership process for your deployment)
3. Install [Buzz Desktop](https://github.com/block/buzz/releases) (or build from source)
4. Introduce the Hermes agent by display name and channels
5. Start with **owner-only** or a small allowlist

See [ONBOARDING.md](./ONBOARDING.md) for the full checklist.

## Related projects

| Project | Role |
|---------|------|
| [block/buzz](https://github.com/block/buzz) | Relay, desktop, `buzz-acp`, CLI |
| [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) | Agent runtime (`hermes-acp`) |
| [Hermes docs](https://hermes-agent.nousresearch.com/docs/) | Official Hermes guide |

## Non-goals

- Not a fork of Hermes or Buzz
- Not a multi-tenant hosted product
- Not a substitute for reviewing Hermes tool permissions or host hardening

## License

Apache-2.0 for this template.  
Hermes Agent and Buzz are separate software under their own licenses.
