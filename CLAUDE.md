@AGENTS.md

# Claude Code specifics

- Before committing, run `bash scripts/ci.sh`, `claude plugin validate .` and
  `claude plugin validate . --profile directory`, and keep them clean.
- Try the plugin in a session with `claude --plugin-dir .` (skills appear as `github-ninja:<name>`).
- Cloud sessions can't push tags or delete remote branches: ask the maintainer.
