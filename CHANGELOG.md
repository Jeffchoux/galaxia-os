# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com); versioning follows SemVer.

## [0.1.0] - 2026-08-24

### Added
- Community-edition scaffold: LiteLLM gateway stack (loopback-only bindings, docker compose, optional pgvector profile for usage/budgets).
- Example model catalog: stable frontier aliases plus commented free-tier routes (Groq, NVIDIA NIM, Cerebras, Google AI Studio, Mistral, OpenRouter).
- `install.sh` — idempotent installer, no sudo, Docker or Node >= 20 paths.
- `scripts/doctor.sh` — key audit + real 5-token probes of every configured endpoint, with latency and failure-count exit code.
- Documentation: ARCHITECTURE, PROVIDERS (quotas verified August 2026), HARNESSES, bilingual README.
- Governance files: MIT LICENSE, CONTRIBUTING, SECURITY policy.
