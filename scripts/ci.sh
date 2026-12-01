#!/usr/bin/env bash
# This repo's own checks. CI runs it through the shared check workflow (rjstone/plugin-marketplace),
# which also runs `claude plugin validate`; run that yourself before committing.
# Optional environment: CI_BASE_SHA (commit to compare skill versions with), CI_BADGES (file
# that extra badge lines are appended to).
set -euo pipefail
cd "$(dirname "$0")/.."

# The generator's checks (from the template): its tests, every generated file up to date
# (manifests, .claude-plugin/icon.png, skills/index.json, cliff.toml, package.json), types.
npm test
node scripts/build.ts --check
npm run typecheck
python3 scripts/check_skill_versions.py "${CI_BASE_SHA:-}"
python3 -m unittest discover -s tests -v
python3 scripts/pins.py --check

if [ -n "${CI_BADGES:-}" ]; then
  skills=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')
  echo "skills|skills|$skills|blue" >> "$CI_BADGES"
fi
