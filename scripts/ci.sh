#!/usr/bin/env bash
# This repo's own checks. CI runs it through the shared check workflow (rjstone/plugin-ci),
# which also runs `claude plugin validate`; run that yourself before committing.
# Optional environment: CI_BASE_SHA (commit to compare skill versions with), CI_BADGES (file
# that extra badge lines are appended to).
set -euo pipefail
cd "$(dirname "$0")/.."

# assets/icon.png is the one to edit; Claude Code finds the copy in .claude-plugin/ (the
# manifest has no "icon" key: the claude.ai marketplace sync warns about it as unknown).
cmp assets/icon.png .claude-plugin/icon.png || {
  echo "::error file=.claude-plugin/icon.png::differs from assets/icon.png (copy it again)"
  exit 1
}
python3 scripts/build_skills_index.py --check
python3 scripts/check_skill_versions.py "${CI_BASE_SHA:-}"
python3 -m unittest discover -s tests -v
python3 scripts/pins.py --check

if [ -n "${CI_BADGES:-}" ]; then
  skills=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')
  echo "skills|skills|$skills|blue" >> "$CI_BADGES"
fi
