# Contributing

Thanks for improving the Hermes × Buzz starter kit.

## Scope

In scope:

- Onboarding docs and checklists
- Scripts (`onboard`, `doctor`, `run`)
- Example systemd / launchd units
- Prompt templates and env examples

Out of scope (send upstream instead):

- Hermes Agent core → [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent)
- Buzz relay / desktop / ACP harness → [block/buzz](https://github.com/block/buzz)

## Rules

1. **No secrets or personal config** — use `CHANGE_ME`, `example.com`, `/path/to/…`
2. **No private hostnames, emails, or home paths**
3. Prefer small, documented diffs
4. Keep scripts `bash` + portable where practical; `set -euo pipefail`
5. Do not add installers that pipe unpinned remote scripts beyond documenting
   official upstream installers

## Dev loop

```bash
./scripts/onboard.sh </dev/null
./scripts/doctor.sh   # expect fail until local tools + .env are real
```

## License

Contributions are under Apache-2.0 (see [LICENSE](./LICENSE)).
