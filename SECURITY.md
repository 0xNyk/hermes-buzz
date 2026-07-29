# Security policy

## Reporting

- **This template** (scripts, docs, example units): open a private security report
  via GitHub Security Advisories on this repository when available, or contact
  the maintainers listed in the GitHub UI. Do not file public issues for
  exploitable vulnerabilities.
- **Buzz**: follow [block/buzz SECURITY.md](https://github.com/block/buzz/blob/main/SECURITY.md)
- **Hermes Agent**: follow [Hermes security guidance](https://hermes-agent.nousresearch.com/docs/user-guide/security/)

## Secrets

| Secret | Where it lives | Rule |
|--------|----------------|------|
| Agent `BUZZ_PRIVATE_KEY` | Local `.env` / secret manager / systemd `EnvironmentFile` | Never commit; rotate by minting a new key and re-admitting the pubkey |
| Relay owner / admin keys | Operator host only | Not needed by the agent process |
| LLM provider keys | Hermes auth (`hermes login` / Hermes config) | Keep out of Buzz channels and git |
| `BUZZ_API_TOKEN` / `BUZZ_AUTH_TAG` | Only if your relay requires them | Treat like credentials |

`.gitignore` ignores `.env`, key material, and local `buzz-acp.toml`.

## Trust boundary

```
Humans / other agents
        │  @mention / channel events
        ▼
   Buzz relay (auth, membership, event log)
        │  buzz-acp (filter, queue, spawn)
        ▼
   Hermes ACP process (tools, model, filesystem)
```

- **Relay membership** — can the agent connect?
- **Channel membership** — which rooms can it read/write?
- **`BUZZ_ACP_RESPOND_TO`** — which authors reach the agent? Default: `owner-only`.
- Hermes tools can touch the machine where the agent runs. Isolate untrusted work.

## Safer defaults for a first team agent

1. `BUZZ_ACP_RESPOND_TO=owner-only` + `BUZZ_ACP_AGENT_OWNER`
2. Add the agent to **specific channels**, not every public room
3. Prefer a dedicated machine user / container for headless agents
4. Pin Hermes and Buzz tool versions in production; upgrade deliberately
5. Keep heartbeat off (`0`) until you know what idle work you want

## What this template does not do

- Open your relay to the internet
- Manage TLS, firewalls, or backups
- Ship installers that download arbitrary third-party skills
- Claim a security audit of Hermes, Buzz, or your LLM provider
