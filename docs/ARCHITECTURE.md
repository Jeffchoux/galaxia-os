# Architecture

## Topology

```
┌───────────────────────────────────────────────────────────────────────────┐
│                                  browser                                  │
│            cockpit UI — model wheel · badges · session panels              │
└───────────────────────────────────┬───────────────────────────────────────┘
                                    │ HTTP
┌───────────────────────────────────▼───────────────────────────────────────┐
│                        cockpit  (SvelteKit, :3001)                        │
│      conversation store · model router · badge/health aggregator          │
└────────────┬─────────────────────────────────────────┬────────────────────┘
             │ OpenAI-compatible JSON                  │ spawn stdio/PTY
┌────────────▼─────────────────────┐   ┌─────────────────▼──────────────────┐
│  LiteLLM gateway                 │   │  harness CLIs (headless)           │
│  :4000   inference proxy         │   │  claude -p · codex exec            │
│  :4001   admin / budgets UI      │   │  gemini -p · dsh (ACP agent)       │
└────────────┬─────────────────────┘   └─────────────────┬──────────────────┘
             │ HTTPS — egress allowlist                  │ vendor CLIs reach their own APIs
┌────────────▼───────────────────────────────────────────▼──────────────────┐
│ providers: Anthropic · OpenAI · Google · Groq · Cerebras · NVIDIA NIM     │
│            Mistral · Moonshot · DeepSeek · OpenRouter                      │
│ local:     Ollama (vault mode, loopback only)                             │
└───────────────────────────────────────────────────────────────────────────┘
```

## Components & ports

| Component | Bind | Purpose |
|---|---|---|
| cockpit (SvelteKit) | `127.0.0.1:3001` | browser UI, sessions, wheel |
| litellm proxy | `127.0.0.1:4000` | OpenAI-compatible inference endpoint |
| litellm admin | `127.0.0.1:4001` | usage/budget dashboard |
| ollama (vault mode) | `127.0.0.1:11434` | local models, zero egress |
| pgvector (`db` profile) | internal compose network only | usage & budget persistence |

## Request lifecycle

1. The cockpit sends a standard `/v1/chat/completions` payload to `:4000`, authenticated with `LITELLM_MASTER_KEY`.
2. The gateway resolves the model alias from its catalog, applies `drop_params`, routes to the provider, records spend against the rolling 30-day budget.
3. If the vault is locked (see below), any non-loopback upstream is rejected before a byte leaves the machine.
4. Harness requests take another path entirely: the cockpit spawns `claude`/`codex`/`gemini`/`dsh` as child processes; those CLIs authenticate themselves (OAuth subscription or key) and stream results back. They never see the gateway keys.

## Sovereignty rules

### Loopback-only by default
Every published port binds `127.0.0.1`. Exposing the cockpit requires a deliberate operator decision: reverse proxy with TLS *and* authentication (the gateway key must never be the only barrier on a public interface).

### Egress allowlist
Recommended posture: default-deny outbound, permit DNS plus 443 to the provider hosts listed in `docs/PROVIDERS.md`. Illustrative sketch (refine for your distro):

```
ALLOWED = api.openai.com api.anthropic.com generativelanguage.googleapis.com
          api.groq.com api.cerebras.ai integrate.api.nvidia.com
          api.mistral.ai api.moonshot.ai openrouter.ai api.deepseek.com

ufw default deny outgoing
for fqdn in $ALLOWED: resolve at firewall-reload time and allow out to each IP port 443/tcp
```

Caveat: provider IPs churn (CDNs). Resolve FQDNs dynamically — nftables sets refreshed by a timer, or dnsmasq `ipset`/`nftset` — rather than static rules baked once.

### Vault lock invariant
With `VAULT_MODE=local`, the vault is locked and this holds:

```
IF route.upstream is NOT loopback THEN reject(request, 453 "vault locked")
```

Enforced per request inside the gateway path, not by policy documents or conventions. A locked vault cannot silently leak a prompt to a remote API, even if someone adds a new route to the catalog. Unlocking is an explicit config change that shows up as a diff on disk.

### Credential hygiene
Harness credentials live under user homes (`~/.claude`, `~/.codex/auth.json`, `~/.gemini/oauth_creds.json`) and must stay out of images, volumes and backups shared across tenants. Gateway keys live only in `.env` (chmod 600 recommended), never in shell history or logs.
