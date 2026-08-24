# Harnesses — consuming subscriptions from the cockpit

Galaxia treats subscription-backed CLIs as first-class model sources: instead of paying per token, the cockpit spawns the CLI headless inside a project directory and resumes its sessions across conversation turns.

Flags below were verified against the CLI builds current as of August 2026.

## Claude Code (Claude Max subscription)

```bash
claude                     # interactive login on first use (/login → OAuth)
claude setup-token         # long-lived OAuth token for servers/CI (avoids re-login)
claude -p "summarize this repo"                    # headless print mode
claude -p --output-format json "…"                 # machine-readable result incl. session_id
claude -p --resume <session_id> "next instruction" # resume a session headless
claude -p -c "go on"                               # continue most recent session
```

Cockpit integration: spawn with `-p --output-format stream-json --verbose`, read `session_id` from the init event, resume every later turn with `--resume <id>`. Useful knobs: `--model`, `--max-turns`, `--permission-mode`.

Keepalive cron (advised): a trivial daily ping keeps OAuth state warm and detects breakage early.

```
17 5 * * * cd /srv/galaxia && claude -p "reply with ok" >/dev/null 2>&1
```

Credentials: `~/.claude` — chmod 600, never baked into images.

## Codex (ChatGPT subscription)

```bash
codex login                # ChatGPT OAuth → subscription usage
codex login status
codex login --api-key      # alternative: pay-per-token API billing
CODEX_API_KEY=sk-… codex exec "…"                   # key mode via env

codex exec "fix the failing tests"                  # headless run
codex exec --json "…"                               # structured event stream
codex exec resume last                              # resume latest session
codex exec resume <SESSION_ID>                      # resume a specific one
```

Useful knobs: `-C <dir>` working directory, `--sandbox read-only|workspace-write`, `--model`. Interactive history browser: `codex resume`.

Credentials: `~/.codex/auth.json`.

## Gemini CLI (API key or AI Pro OAuth)

Two auth paths:

- `export GEMINI_API_KEY=…` — AI Studio free quota (Flash ~1500 RPD).
- interactive `/auth` → *Login with Google* — consumes an AI Pro/Ultra subscription's higher quotas.

```bash
gemini -p "draft release notes"            # headless print mode
gemini --checkpointing                     # enable session state saving
gemini -r latest                           # resume latest checkpoint
gemini -r <checkpoint-name>
gemini --skip-trust                        # skip folder-trust dialog (automation)
gemini -y                                  # auto-approve tool calls (sandbox caution)
```

Credentials: `~/.gemini/oauth_creds.json` (OAuth) or the env var alone (API key).

## DeepSeek harness (`dsh`) via ACP

The DeepSeek harness runs as an [ACP](https://agentclientprotocol.com) agent over stdio JSON-RPC: the cockpit spawns it once per workspace (`dsh --acp`), then exchanges `initialize` / `session/new` / `session/prompt` messages. Authentication uses `DEEPSEEK_API_KEY` from `.env`. This keeps DeepSeek on the same session/resume semantics as the other harnesses without shelling through the gateway.
