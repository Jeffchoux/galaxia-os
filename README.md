# GALAXIA OS — a self-hosted AI operating system for your VPS

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

Galaxia OS turns a bare VPS into a single, self-owned cockpit for AI work.
It unifies your LLM subscriptions (Claude Code, ChatGPT/Codex, Gemini CLI), the strongest free
tiers available today (NVIDIA Nemotron, GLM and gpt-oss served by Groq, Cerebras, NVIDIA NIM,
OpenRouter `:free`) and your paid API keys behind one OpenAI-compatible gateway.
One URL, one model wheel, per-conversation cost visibility — and a zero-egress mode when you
want nothing to leave the machine.

> **Status (honest).** This repository is the community-edition scaffold: the gateway stack,
> operational tooling and documentation ship here first. The browser cockpit is being extracted
> from the internal edition and lands incrementally — see [Roadmap](#roadmap).

## Features

| Feature | Status | Description |
|---|---|---|
| Unified model wheel | Core / CE port in progress | Frontier and free-tier models side by side; switch mid-project without losing thread context. |
| Per-conversation model badges & health probes | Core / CE port in progress | Every conversation shows its active model with live status and rolling latency. `scripts/doctor.sh` is the CLI twin of this system. |
| Multi-harness sessions | Shipped (CLI layer) | `claude -p`, `codex exec`, `gemini -p` spawned headless with resumable sessions; DeepSeek harness joins via ACP. See [docs/HARNESSES.md](docs/HARNESSES.md). |
| Sovereign local vault mode | Gateway-enforced invariant | Ollama-only mode: while the vault is locked the gateway refuses any upstream that is not loopback. Zero egress, enforced per request. |
| Telegram control | Roadmap | Drive jobs and collect results from a bot. |
| Voice STT/TTS | Roadmap | Dictation and spoken replies in the cockpit. |

## Quick start

Requirements: Docker with the compose plugin (or Node >= 20 for cockpit development).

```bash
git clone https://github.com/galaxia-os/galaxia-os.git
cd galaxia-os
./install.sh              # prepares .env, generates gateway config, starts the stack
$EDITOR .env              # fill the keys you want — free tiers need no card
./scripts/doctor.sh       # real probes of every configured endpoint + latency

curl -s http://127.0.0.1:4000/v1/models \
  -H "Authorization: Bearer $(grep '^LITELLM_MASTER_KEY=' .env | cut -d= -f2-)"
```

Optional usage/budget database (pgvector): `docker compose --profile db up -d`.

Everything binds to `127.0.0.1`. Exposing anything publicly is a deliberate operator decision —
read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) first.

## Architecture

```
browser ──► cockpit (SvelteKit :3001) ──► LiteLLM gateway (:4000 API / :4001 admin) ──► providers
                    │
                    └──► harness CLIs, headless & resumable:
                         claude -p · codex exec · gemini -p · dsh (ACP)
```

Full diagram, request lifecycle and sovereignty rules: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Provider matrix

Free tiers verified August 2026. Details and paid frontier pricing: [docs/PROVIDERS.md](docs/PROVIDERS.md).

| Provider | Tier | Free allowance |
|---|---|---|
| OpenRouter (`:free` models) | free | 50 req/day → 1000 req/day after a one-time $10 credit purchase |
| NVIDIA NIM | free | ~40 req/min |
| Cerebras | free | ~1M tokens/day |
| Groq | free | per-model rate limits (no card required) |
| Google AI Studio | free | Gemini Flash ~1500 requests/day; Pro heavily limited |
| Mistral | free | "Experiment" plan, ~1B tokens/month |
| Anthropic · OpenAI · Google · Mistral · Moonshot · DeepSeek | paid | pay-per-token or subscription via harness CLIs |

## Security model

- **Loopback-only gateways.** All published ports bind `127.0.0.1`; nothing listens on public interfaces by default.
- **Egress allowlist.** The VPS firewall should permit outbound 443 only to the provider hosts listed in docs/PROVIDERS.md. Everything else drops.
- **Vault lock invariant.** With `VAULT_MODE=local`, the gateway rejects any upstream that is not loopback (Ollama). This is checked at request time, not by convention — a locked vault cannot silently leak a prompt to a remote API.

## Roadmap

No dates on purpose — items land when they are done.

1. Cockpit UI extraction (SvelteKit): model wheel, badges, session panels.
2. Harness session manager: spawn/resume claude/codex/gemini/dsh from conversations.
3. Usage & budget dashboard on the pgvector profile.
4. Telegram control bot.
5. Voice STT/TTS.
6. Hardened multi-tenant mode (per-user keys, quotas, audit log).

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — topology, ports, sovereignty rules
- [docs/PROVIDERS.md](docs/PROVIDERS.md) — free quotas and paid pricing, August 2026
- [docs/HARNESSES.md](docs/HARNESSES.md) — consuming subscriptions via CLI harnesses
- [CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md) · [CHANGELOG.md](CHANGELOG.md)

## License

[MIT](LICENSE) — © 2026 Galaxia OS contributors.

---

# GALAXIA OS — édition communautaire (français)

Galaxia OS transforme un VPS nu en cockpit unique et souverain pour le travail IA.
Elle réunit vos abonnements LLM (Claude Code, ChatGPT/Codex, Gemini CLI), les meilleurs paliers
gratuits du moment (NVIDIA Nemotron, GLM et gpt-oss servis par Groq, Cerebras, NVIDIA NIM,
OpenRouter `:free`) et vos clés payantes derrière une passerelle compatible OpenAI.
Une seule URL, une molette de modèles, un coût visible par conversation — et un mode zéro-egress
quand vous ne voulez rien laisser sortir de la machine.

**Démarrage rapide**

```bash
./install.sh          # prépare .env, génère la config passerelle, démarre la pile
$EDITOR .env          # renseignez les clés utiles (les paliers gratuits ne demandent pas de carte)
./scripts/doctor.sh   # sonde réellement chaque endpoint configuré + latence
```

**Sécurité** : tout écoute sur `127.0.0.1` uniquement ; allowlist d'egress côté pare-feu ;
verrou du coffre local (mode Ollama) refusant tout upstream non-loopback, vérifié à chaque requête.

**Statut** : ce dépôt est le squelette de l'édition communautaire — la couche passerelle,
les outils et la documentation arrivent en premier ; le cockpit navigateur est extrait
progressivement de l'édition interne (voir Roadmap, sans dates volontairement).

**Licence** : [MIT](LICENSE).
