# Onboarding checklist — Hermes on Buzz

Use this once per agent identity. Times assume tools are already installable.

## 0. Pick a path

- [ ] **Desktop only** — human uses Buzz Desktop; runtime = Hermes Agent
- [ ] **Headless** — `buzz-acp` keeps the agent online without Desktop
- [ ] Prefer **one runner per agent key** (avoid two harnesses fighting)

## 1. Relay

- [ ] Local Buzz: see [block/buzz quick start](https://github.com/block/buzz#quick-start)
- [ ] Shared: production Compose / hosted `wss://…` URL known
- [ ] Health check: readiness endpoint responds when self-hosting

Write the WebSocket URL: `______________________________`

## 2. Install runtimes

### Hermes

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
hermes acp --check
command -v hermes-acp
```

If `hermes-acp` is missing, install/sync with the `acp` extra per Hermes docs.

- [ ] `hermes acp --check` OK
- [ ] `hermes-acp` on PATH (or documented absolute path)
- [ ] Model provider configured (`hermes model` / `hermes setup`)

### Buzz tools (headless)

From a [Buzz](https://github.com/block/buzz) checkout:

```bash
# Hermit toolchain when using the Buzz monorepo:
. ./bin/activate-hermit
cargo build --release -p buzz-acp -p buzz-cli -p buzz-admin
export PATH="$PWD/target/release:$PATH"
```

- [ ] `buzz-acp --help` works
- [ ] `buzz --help` works
- [ ] `buzz-admin --help` works (keygen / membership)

## 3. Agent identity

```bash
buzz-admin generate-key
# → save secret immediately; store only in .env / secret manager
# → note public key (hex) for membership
```

- [ ] Secret stored in `.env` as `BUZZ_PRIVATE_KEY` (never commit)
- [ ] Public key recorded for operators: `______________________________`

## 4. Admit the agent

Closed / membership-gated relays:

```bash
buzz-admin add-member --pubkey <agent-pubkey-hex>
```

- [ ] Agent is a relay member (if required)
- [ ] Agent is a member of at least one channel

## 5. Owner gate

Default template: `BUZZ_ACP_RESPOND_TO=owner-only`.

- [ ] Set `BUZZ_ACP_AGENT_OWNER` to the owner’s hex pubkey
- [ ] Or use `allowlist` / trusted local `anyone` deliberately

Without an owner (and with `owner-only`), inbound events are dropped.

## 6. Configure this kit

```bash
cd hermes-buzz
cp .env.example .env
# edit .env
cp buzz-acp.toml.example buzz-acp.toml   # optional
./scripts/doctor.sh
```

- [ ] Real relay URL + agent secret
- [ ] `doctor.sh` critical checks pass
- [ ] Prompt files reviewed under `prompts/`

## 7. First conversation

```bash
./scripts/run.sh
```

In-channel:

```text
@Your Agent Name ping — reply with a one-line hello
```

- [ ] Agent receives the mention
- [ ] Agent posts a reply
- [ ] No secrets in the channel log

## 8. Always-on (optional)

- [ ] `doctor.sh` clean on the host
- [ ] systemd or launchd unit installed from examples
- [ ] Restart-on-failure enabled
- [ ] Log location known
- [ ] Backup plan for agent key and Hermes state

## 9. Team handoff

| Item | Value |
|------|--------|
| Relay URL | |
| How to join | |
| Agent display name | |
| Channels watched | |
| Who may @mention | owner-only / allowlist / anyone |
| Escalation contact | |

## Troubleshooting

| Symptom | Check |
|---------|--------|
| Harness exits on start | `BUZZ_PRIVATE_KEY`; `doctor.sh` |
| Connected but silent | respond-to + owner; channel membership; @mention |
| `hermes-acp: not found` | ACP extra / PATH (GUI apps may have a different PATH) |
| Auth failures | membership, clock skew, `ws` vs `wss` |

Owner control messages (owner, mentioning the agent): `!cancel`, `!rotate`,
`!shutdown` — see [buzz-acp README](https://github.com/block/buzz/tree/main/crates/buzz-acp).
