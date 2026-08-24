# Contributing

Thanks for helping make Galaxia OS better. Keep it sober, keep it working.

- **Issues**: state your environment (OS, Docker/Node versions), expected vs actual behaviour. Redact all secrets — see SECURITY.md.
- **PRs**: small and focused; one feature or fix per PR.
- **Commits**: Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
- **Shell changes** must pass:

  ```bash
  bash -n install.sh scripts/doctor.sh
  shellcheck install.sh scripts/doctor.sh   # when available
  ```

- **YAML changes** must parse (`docker compose config` or equivalent).
- **No secrets, no personal data, no client identifiers** — in code, docs, logs or tests.
- Docs: English first; French translations live in their dedicated sections.
- By contributing you agree your work is released under the repository's MIT licence.
