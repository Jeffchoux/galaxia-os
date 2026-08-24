# Providers — free & frontier access (August 2026)

Verified quotas as of 2026-08-24. Free tiers change without notice — re-check
before building on them. All prices are USD per million tokens (in/out).

## Reliable FREE access

| Channel | Real quota | Notable models |
|---|---|---|
| OpenRouter `:free` | **50 req/day** → **1,000 req/day** after a one-time $10 credit purchase (lifetime) | Nemotron 3 Ultra 550B, GLM-5.2, Qwen3 Coder 480B, gpt-oss-120b |
| NVIDIA NIM (build.nvidia.com) | ~40 RPM, free dev key | Nemotron 3 family, DeepSeek, Llama |
| Cerebras | ~1M tokens/day, no card | gpt-oss-120b (~30K TPM) |
| Groq | Per-model limits (e.g. llama-3.1-8b: 14,400 RPD; TPM is the real bottleneck) | gpt-oss-120b, Llama 4 Scout, Qwen3-32B |
| Google AI Studio | Permanent free tier: Flash ~10 RPM / **1,500 RPD**; Pro very limited (~50-100 RPD). Data may be used for training | Gemini 3.x Flash |
| Mistral La Plateforme | "Experiment" tier: ~**1B tokens/month**, all models incl. Large 3, SMS verification | mistral-large-latest, Codestral |

Pitfalls: free pools get lowest priority (429s at peak), catalogs change
without notice, some endpoints train on your prompts (OpenRouter lets you
disable that in routing settings).

## Frontier PAID models

| Model | API id | Context | Price /Mtok | Strength |
|---|---|---|---|---|
| Claude Opus 5 | `claude-opus-5` | 1M | 5 / 25 | reasoning, agentic coding (also in Claude Max subscription) |
| Claude Sonnet 5 | `claude-sonnet-5` | 1M | 2 / 10 (intro until Aug 31) | best price/perf Anthropic |
| GPT-5.6 Sol | `gpt-5.6-sol` | 1.05M | 5 / 30 | #1 coding/agentic benchmarks |
| GPT-5.6 Terra | `gpt-5.6-terra` | 1.05M | 2 / 12 | flagship quality, cheaper |
| GPT-5.6 Luna | `gpt-5.6-luna` | 1.05M | 0.20 / 1.20 | high volume, low latency |
| Gemini 3.1 Pro | `gemini-3.1-pro-preview` | 2M | 2 / 12 (≤200K) | best Google frontier, huge context |
| Gemini 3.7 Flash | `gemini-3.7-flash` | 1M | cheap | fast daily driver |
| DeepSeek V4 Pro | `deepseek-v4-pro` | 1M | promo 0.435 / 0.87 | open weights, strong coder |
| Kimi K3 | `moonshotai/kimi-k3` | 1.05M | 3 / 15 | top open-weights (SWE/Terminal bench) |
| GLM-5.3 | z.ai | 200K+ | 1.40 / 4.40 | ties K3 as best open-weights |
| Grok 4.6 | `grok-4.6` | 500K | 2 / 6 | xAI frontier |
| Mistral Large 3 | `mistral-large-latest` (=2512) | 128K | see mistral.ai | EU-hosted frontier |

Rule of thumb used by Galaxia: subscriptions first (Claude Max via Claude Code
OAuth, ChatGPT/Codex, Google AI Pro), then free mass-tier models, then paid
API credits — always explicit, never by default.
