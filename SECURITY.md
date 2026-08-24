# Security Policy

## Reporting a vulnerability

Use GitHub's private vulnerability reporting on this repository (**Security tab → Report a vulnerability**). Do not open a public issue for anything exploitable.

## Never publish secrets

- No API keys, tokens, `.env` contents, or logs containing `Authorization` headers in issues, PRs or screenshots.
- If a key leaked anywhere public: revoke it at the provider first, then file a private report.

## Supported versions

| Version | Supported |
|---|---|
| 0.1.x | yes |

## Scope notes

- The stack is designed loopback-only by default. Public exposure (reverse proxy, TLS, authentication) is an operator decision documented in docs/ARCHITECTURE.md — misconfiguration reports are welcome as regular issues.
- The vault lock invariant (no non-loopback upstream while locked) is security-relevant: regressions there are treated as vulnerabilities.
