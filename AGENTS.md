# AGENTS.md

Instructions for coding agents working in this repository (any harness).

## What this repo is

`github-ninja`: GitHub know-how for coding agents (gh CLI and API, GitHub Actions, Dependabot,
code and secret scanning), packaged once and shipped in several harness formats. Today it holds
only skills; commands, agents or hooks may follow.

## Layout rules

- **The repo root is the plugin.** Skills are harness-neutral, so they live once in
  `skills/<name>/SKILL.md` (no per-harness copies, no symlinks: Windows needs admin rights for
  them). A format that needs files elsewhere points its manifest at `skills/` or has a script
  generate the copy.
- **Every manifest is generated** from `plugin.config.json` by `node scripts/build.ts` (Node
  22.18 or later; `--check` reports a stale or missing file). Never hand-edit a generated file:
  change the config and rebuild. The generator comes from
  [rjstone/harness-plugin-template](https://github.com/rjstone/harness-plugin-template):
  `scripts/build.ts`, `generate.ts`, `types.ts`, `frontmatter.ts`, `.tests/build.test.ts`,
  `tsconfig.json` and `scripts/release.sh` are the template's files, so fix them there first,
  then copy them here. Its `DESIGN.md` lists the files each harness looks for. Turn a harness on
  in `harnesses` to add its manifest.
- Per-format files:
  - Claude Code: `.claude-plugin/plugin.json` (the plugin) and `.claude-plugin/marketplace.json`
    (a one-plugin local marketplace, source `./`), both generated. Skills are found in `skills/`
    by default.
  - Cursor: `.cursor-plugin/plugin.json`, generated, with `displayName` (as Cursor's official
    plugin-template sets it), `"logo": "assets/icon.png"` and no
    component path fields (a path field would replace Cursor's default `skills/` discovery).
    There is no `.cursor-plugin/marketplace.json`: this is a single-plugin repo.
  - skills.sh (`npx skills add rjstone/github-ninja-plugin`): no manifest; it finds `skills/`.
    `skills.sh.json` (hand-written) only groups the skills on the repo's skills.sh page. Add a
    new skill to a group there; skills.sh re-reads the file when someone installs from the repo
    with the `skills` CLI, telemetry on.
  - opencode HTTP catalog: `skills/index.json`, generated (it lists each skill's files and
    `metadata.version`).
  - Code that only one harness can run (an opencode plugin package, a Codex manifest if Codex
    stops reading the Claude one) goes in a top-level folder named after that harness
    (`opencode/`, `codex/`).
- The plugin icon is `assets/icon.png` (square PNG, 512-2048 px, under 2 MB; no SVG or WebP),
  the one to edit. The generator copies it to `.claude-plugin/icon.png` and points Cursor's
  `logo` at it. `.claude-plugin/plugin.json` has no `"icon"` key: the claude.ai marketplace sync
  (Agent SDK) warns about it as an unknown key (2026-11-28).
- Keep `README.md`'s skill table and install section in sync with `skills/` and the formats.

## Skills

- Frontmatter: `name` (= folder name), `description`, and a `metadata` block with
  `version: "X.Y.Z"`; copied skills also carry `upstream:` (a GitHub tree URL pinned to a commit).
- **Copied skills** (from github/awesome-copilot, cli/cli, ...): copy the folder unchanged, add
  the upstream `LICENSE` as `LICENSE.txt` inside it, add the `metadata` block, and record the
  repo, commit and folder in `NOTICE`. Only copy from repos whose licence allows it (MIT,
  Apache-2.0, ...). List any local edit to a copied skill in `NOTICE`. Before adding, read the
  whole skill: no hidden instructions, no `curl | sh`, no unexpected hosts.
- **Skills written here** (`github-pages`, `github-apps`, `repo-badges`,
  `github-mcp-config`, `security-advisories`, `workflows-actions-reuse`,
  `github-markdown`): only for a topic with
  no upstream skill worth copying. They are MIT under the repo's `LICENSE`, so they have no `LICENSE.txt`,
  `metadata.upstream` or `NOTICE` entry, and the upstream sync skips them. Before merging a
  new one or a large change, test it the superpowers `writing-skills` way: give the same tasks
  to a subagent with and without the skill, keep only what fixes a failure seen without it, and
  re-test after the fixes. Pin every action a skill shows as
  `uses: owner/repo@<commit SHA> # vX.Y.Z`, looked up, never from memory: `pins.py --check` (CI)
  fails unless the SHA is that tag's commit, and `--update` (the `deps-sync` PR) moves these pins
  to each action's newest release and bumps the skill's patch version.
- **Updating from upstream** is automated: `.github/workflows/upstream-sync.yml` (daily, or by
  hand) runs `scripts/sync_upstream.py --apply`, which compares each skill's upstream folder at
  its pinned commit with upstream's default branch and, for each changed one, copies the new
  folder, refreshes `LICENSE.txt`, re-pins `metadata.upstream` and bumps `metadata.version`
  (minor if files were added or removed, else patch). All pending updates go on one bot branch,
  `upstream-sync`, rebuilt from `main` on every run, with one PR: a later update to any skill
  joins the open PR. Don't push to `upstream-sync` unless you mean to take it over: the workflow
  stops updating a branch that has non-bot commits. Before merging, read the upstream diffs
  linked in the PR. A skill flagged "local edits" had drifted from upstream and the sync
  overwrote that drift: re-apply what is still wanted and list it in `NOTICE`.
  Report only, locally: `python3 scripts/sync_upstream.py`.
- **Tool pins**: when a copied skill installs a tool (a `gh` extension, an npm package, ...),
  pin it to a release in `skill-pins.json` instead of editing the skill by hand: a regex `match`
  for upstream's install text, the `replace` text with `{version}`, the tool's `repo`, and the
  pinned `version` tag. `python3 scripts/pins.py --apply` writes pins, `--check` (CI) verifies
  them, `--update` moves them to the newest stable release (and does the same for action pins in
  skills written here, which need no entry in `skill-pins.json`). Tests: `tests/` (`unittest`,
  offline). `sync_upstream.py` re-applies pins
  after every upstream update, and a pin is not counted as a local edit. Pin binary (precompiled)
  `gh` extensions to a release tag, the only form `gh extension install --pin` takes for them.
  Tool bumps arrive in their own PR (`deps-sync` branch, `chore(deps): ...`), separate from
  skill content updates (`upstream-sync` branch, `chore(skills): ...`); don't push to either
  branch unless you mean to take it over.
- **Every change to a skill bumps its `metadata.version`** (CI fails otherwise:
  `scripts/check_skill_versions.py`): major for breaking or rewritten guidance, minor for new
  material, patch for fixes and upstream wording updates. Then rebuild (`node scripts/build.ts`) to refresh `skills/index.json`.
- Prefer stdlib-only Python for any script a skill ships, so it runs without an install step.

## Privacy and safety

This repository is public. Never commit secrets (API keys, tokens) or paths and names from
private repositories or machines.

## Versioning, commits and releases

- **Conventional commits**: `feat:`, `fix:`, `docs:`, `refactor:`, `perf:`, `test:`,
  `chore:`/`ci:`/`build:`, optional scope (`feat(skills): ...`), `!` or a `BREAKING CHANGE:`
  footer for breaking changes. git-cliff groups the changelog by these (`cliff.toml`).
- The plugin version (`version` in `plugin.config.json`, written into every manifest) is the
  bundle's release version;
  each skill also has its own `metadata.version`. Adding or removing a skill is at least a minor
  plugin bump.
- **`CHANGELOG.md` is generated**: never edit it by hand
  (`npx git-cliff@2.14.2 -o CHANGELOG.md`).
  `cliff.toml` skips merge commits. A pull request that was squash-merged under GitHub's default
  "Merge pull request #N" title is then skipped too: give it its real conventional title in
  `changelog.commitPreprocessors` in `plugin.config.json` (see the one for #10; the generator
  writes it into `cliff.toml`), or squash with a conventional title in the first place.
- Commit straight to `main` unless a change is large enough to want review on a branch.

Releasing `vX.Y.Z`, either way:

- **From a clone** (people and agents; no tag to push):
  1. `bash scripts/release.sh X.Y.Z`: sets `version` in `plugin.config.json`, rebuilds the
     generated files and regenerates `CHANGELOG.md`.
  2. Commit everything as `chore(release): vX.Y.Z` and push `main`, with that commit as the
     newest one of the push.
- **From GitHub**: Actions > release > Run workflow, with `bump` (patch, minor or major) or an
  exact `version`. The workflow runs `scripts/release.sh` and pushes the release commit itself.

`.github/workflows/release.yml` then does the rest: it checks the release commit (the version in
its message equals the manifest's and is above the newest tag; `CHANGELOG.md` has a section for
it), tags it `vX.Y.Z`, publishes a GitHub Release with git-cliff's notes and starts
`rjstone/plugin-marketplace`'s update workflow, which points the `github-ninja@rjstone` entry at the
new tag (otherwise its daily run does). The marketplace step needs the variable
`MARKETPLACE_APP_CLIENT_ID` and the secret `MARKETPLACE_APP_PRIVATE_KEY` in this repo's Actions
settings. A pushed commit that isn't a release commit shows the workflow as skipped. A `vX.Y.Z`
tag pushed by hand is still published. `notify-marketplace.yml` reports a tag to the marketplace
again, by hand. `ci/README.md` in `rjstone/plugin-marketplace` has the details.

Tags must be `vX.Y.Z` (the marketplace ignores other forms, including `claude plugin tag`'s
`name--vX.Y.Z`).

## CI

`.github/workflows/check.yml` is a thin caller of the reusable `check` workflow in
`rjstone/plugin-marketplace` (its shared CI, called at `@main`; `ci/README.md` there documents the
inputs and the `scripts/ci.sh` contract). The three workflow callers are generated from `ci` in
`plugin.config.json` by `node scripts/build.ts`. On every push and pull request it runs `bash scripts/ci.sh`, then
`claude plugin validate` in both profiles, and counts the tests from the log. The caller passes
`fetch-depth: 0` because the skill version check needs history. `release.yml` and
`notify-marketplace.yml` are thin callers too.

`scripts/ci.sh` holds this repo's own checks, in this order: the generator's tests
(`npm test`), every generated file up to date (`node scripts/build.ts --check`: manifests, the
icon copy, `skills/index.json`, `cliff.toml`, `package.json`), `npm run typecheck`, changed
skills bumped `metadata.version` (against `CI_BASE_SHA`; no base means nothing to compare), the
`tests/` Python unit tests, and `pins.py --check`.
When `CI_BADGES` is set it appends the `skills` badge line. It works with no environment set and
never runs `claude plugin validate`.

`upstream-sync.yml` runs the same checks before it pushes its branch: it regenerates
`skills/index.json` (`node scripts/build.ts`), runs `bash scripts/ci.sh` and then the shared `validate` action
(PRs pushed with `GITHUB_TOKEN` don't start `check.yml`; an optional GitHub App token does:
variable `SYNC_APP_CLIENT_ID`, secret `SYNC_APP_PRIVATE_KEY`). With `GITHUB_TOKEN`, the repo
setting "Allow GitHub Actions to create and approve pull requests" must be on.

README badges are SVG files on the orphan branch `badges`
(`https://raw.githubusercontent.com/rjstone/github-ninja-plugin/badges/<name>.svg`); no badge
service is used (the user, 2026-11-28). On pushes to `main`, the marketplace's shared CI renders them offline and
force-pushes them as the branch's only commit: `check`, `tests`, `version` and `license` come
from the shared workflow, and the `skills` line (the count of `skills/*/SKILL.md`) comes from
`scripts/ci.sh`. `scripts/badges.sh` lives in the marketplace's `ci/`.
The one exception is the skills.sh badge in the README (the user, 2026-11-28): skills.sh serves
it, and it shows the repo's install count there.

Third-party actions in the shared workflows are pinned to commit SHAs inside the shared CI; here
the callers reference `rjstone/plugin-marketplace/...@main`. Workflows in this repo (`upstream-sync.yml`)
pin third-party actions to commit SHAs with the version in a comment and set least-privilege
`permissions:`. Pass event values to scripts through `env:`, never by `${{ }}` inside `run:`.
