# TODO

Open work for github-ninja. Done items are removed (the history is in git and `CHANGELOG.md`).

## Coverage gaps (2026-11-27)

GitHub features no skill covers yet, roughly by how often an agent meets them. For each, first
search upstream (github/awesome-copilot, skills.sh) for a skill worth copying; write our own
only if none fits (see AGENTS.md, "Skills written here").

Big gaps (everyday agent work): none left. Pull requests are covered by the copied
github-mcp-server skills; rulesets and releases tested fine without a skill (see "Decided
against").

Medium gaps (Actions and platform depth): none open.

Smaller or niche: none open.

## Template drift report (2026-12-01)

- [ ] Turn on the template drift report. `ci` in `plugin.config.json` has no `templateRepo`, so
  the generated `check.yml` passes no `template-repo` and CI never compares this repo's shared
  files with `rjstone/harness-plugin-template`. Also add the `template-reference` marker to
  `AGENTS.md` (with the template's reference below it), or the drift script's `--apply`
  rewrites `CLAUDE.md` and drops this repo's lines. Then set
  `"templateRepo": "rjstone/harness-plugin-template"` and rebuild.

## Deferred (the user, 2026-11-28)

- **Projects (v2)**: `gh project`, custom fields, automation, GraphQL.
- **Codespaces and dev containers** beyond efficiency (covered by the copied
  `github-codespaces-efficiency`): writing a `devcontainer.json` from scratch, Codespaces
  secrets.
- **Copilot-side features**: coding agent, custom instructions, Copilot code review, GitHub
  Models (overlaps issue #1).

## Out of scope (the user, 2026-11-28)

- **Discussions, wikis, gists**: simple features agents rarely use directly.
- **Organization and enterprise administration** (teams, roles, SSO, audit log): risky for
  agents to act on.

## Known small-model gaps (2026-11-28)

Upstream PRs for two of these, opened 2026-11-28 (the user's fork branches
`rjstone/minor-skill-gaps`): [github/awesome-copilot#6648](https://github.com/github/awesome-copilot/pull/6648)
(merge queue org-only + never-reporting required checks, `diagnose-ci-gate`) and
[superagent-ai/skills#27](https://github.com/superagent-ai/skills/pull/27) (dependency-review must
be a required check, `repo-security-posture`; CLA pending). When merged, the daily upstream
sync brings them here.

Points Haiku or DeepSeek v4.1 Flash got wrong or left out in baselines whose topic otherwise
passed. Fold them into a skill if one is written for the topic, or into a short gotchas
reference if they keep showing up:
- Merge queues need an org-owned repo.
- Immutable releases: notes and title stay editable; assets and the tag don't.
- PyPI trusted publishing checks the workflow that runs the upload (rename it on PyPI when
  publishing moves into another workflow).
- No REST endpoint changes a package's visibility (UI only), and making it public can't be
  undone.
- The dependency-review check only blocks merges when it is a required status check.
- A GitHub App in a ruleset's bypass list must push with its installation token, not
  `GITHUB_TOKEN` (already covered by `github-apps`).
- `workflows-actions-reuse` is not opened for a plain copy. Asked to "give this repo the same
  release workflow the others have" (three identical copies already present), Haiku copied the
  file without opening the skill in 10 of 10 runs, across three descriptions, hurried or not.
  Told to read the skill first, it passed 2 of 2 (it names the duplication and proposes one
  reusable workflow). So the gap is discovery, not content: a small model treats a one-file copy
  as too simple to check skills for. Tasks that name an action or a reusable workflow opened it
  4 of 4, and "move the shared CI into one place" 2 of 3 once the description said so (1 of 4
  before); every run that opened it passed. None of the three descriptions tried closed the copy case;
  see "To decide".
  Small models are used in these tests because they show a skill's weak points better than
  models that can fill gaps from what they already know; passing perfectly on Haiku is not the
  goal (the user, 2026-11-28).
- `gh api`: `--slurp` can't be combined with `--jq`; there is no `-R` flag (use the path or
  `{owner}/{repo}` placeholders); `gh api graphql` exits non-zero when the response has
  `errors`. These belong in the copied `gh` skill (cli/cli upstream).

## Security-audit findings to report upstream (2026-11-28)

skills.sh shows third-party audits per skill (`https://www.skills.sh/rjstone/github-ninja-plugin/<skill>/security/snyk`).
Snyk rates four copied skills HIGH or CRITICAL for wording that is upstream's. Don't edit the
copies (the next upstream sync overwrites local edits): send a PR or issue upstream, and the
daily sync brings the fix here. Each finding was read against the source; Snyk scored all of
them low or medium risk (0.10 to 0.30) inside the HIGH or CRITICAL category.

- [ ] `codeql` (github/awesome-copilot), E004: `references/troubleshooting.md` says "For
  Dependabot PRs, use `pull_request_target` instead of `pull_request`". That gives a run with
  write permissions and secrets to code from the PR. Report: recommend
  `on: pull_request` plus Dependabot secrets, or say that the workflow must not check out or run
  the PR's code under `pull_request_target`.
- [ ] `codeql` (github/awesome-copilot), W007: `references/cli-commands.md` and
  `references/troubleshooting.md` offer `--github-auth-stdin` ("pipe the token"). Report: say to
  pipe it from a secret store or environment variable, never to type or echo the token value in
  a command an agent writes.
- [ ] `dependabot` (github/awesome-copilot), E004: the paragraph on `[dependabot skip]` in
  `SKILL.md` ("Rebase Strategy"). The marker lets Dependabot force-push over, and so discard,
  the commit that carries it. First check whether that paragraph is upstream's or ours (NOTICE
  lists no local edit for this skill). Report or fix: lead with the warning that the commit is
  lost, before saying what the marker does.
- [ ] `gh` (cli/cli), W007: `SKILL.md`, "Authentication", says to run `gh auth token` whenever
  a token is needed. Run bare, it prints the token into an agent's context. Report: show it only
  inside a command substitution or an environment assignment
  (`GH_TOKEN="$(gh auth token)" some-command`), and say never to run it by itself.
- [ ] `secret-scanning` (github/awesome-copilot), W007:
  `references/alerts-and-remediation.md` notes that the alert-details REST endpoint returns the
  secret value "(if permitted)". Report: tell agents to pass `hide_secret=true` (check the
  parameter name in the REST docs first), or to select
  only the fields they need with `--jq`, so the value never reaches their context.

Looked at and left alone: `github-apps` (ours; Snyk's own text says keys and tokens stay out
of context), `gh-attach` (Socket and Snyk: it installs a third-party `gh` extension that gets
GitHub credentials, which is what the skill is; the version is pinned in `skill-pins.json`),
`diagnose-ci-gate` (a rating with no finding text), and the MEDIUM findings W011, W012 and W013
on most skills (reading API responses, a runtime URL, changing a service: what the skills do).

## To decide

- [ ] `workflows-actions-reuse`: split for progressive disclosure, by deciding versus building,
  not by actions versus workflows (the actions-only material is about 25 lines). `SKILL.md`
  keeps sections 1-3 (before you copy, before you write an action, steps or a whole job) and a
  conditional pointer; a `BUILD-shared-ci.md` beside it takes sections 4-9, as `docshelf-build`
  does with its `BUILD-<type>.md` files. The copy and "should this be an action" cases would
  then load about a third of the text. Re-test the "move the shared CI into one place" scenario
  after the split, to see that a small model follows the pointer. A minor version bump.
- [ ] `workflows-actions-reuse`: try different trigger wording in the description (the user has
  ideas, 2026-11-28). Three wordings were tried so far; see "Known small-model gaps".
- [ ] A hook for the copy case that `workflows-actions-reuse` can't reach by description (see
  "Known small-model gaps"): for example a Claude Code `PreToolUse` hook on writes under
  `.github/workflows/` that adds one line, "another repo here has this workflow: read
  workflows-actions-reuse". It would be this plugin's first hook, and other harnesses would need
  their own form. The cheaper alternative is one line in a multi-repo workspace's `AGENTS.md`.
- [ ] Bundle more skills from `github/github-mcp-server` that need the GitHub MCP tools
  (`repository-health-review`, `security-alert-triage`, `release-preparation`)? Its three
  pull-request skills are bundled since 2026-11-28 (the user); no `gh`-based PR skill of
  our own (see "Decided against"). See [issue #1](https://github.com/rjstone/github-ninja-plugin/issues/1).

## Decided against

- Our own GraphQL skill (2026-11-28, the user): Haiku (9/9) and DeepSeek v4.1 Flash (8/9)
  baselines already used `reviewThreads` / `resolveReviewThread` with the thread node id,
  `enablePullRequestAutoMerge`, `enqueuePullRequest`, `--paginate` with `$endCursor`,
  `rateLimit { cost }`, node-id lookups and REST-vs-GraphQL judgement. Their misses were
  `gh api` flag details (listed under "Known small-model gaps").

- Deployments, environments and OIDC to clouds (2026-11-28, the user): too situation-specific.
- Our own GHCR/GitHub Packages and artifact attestations/SBOM skills (2026-11-28, the user):
  no upstream skill worth copying (skills.sh: only hits under ~500 installs or off-topic), and
  baseline agents without a skill (Opus, Haiku and DeepSeek v4.1 Flash) got them right: the
  `org.opencontainers.image.source` label, `packages: write`, "Manage Actions access" for a
  403 from another repo, the multi-arch untagged-cleanup pitfall; `attest-build-provenance` /
  `attest-sbom`, verification pinned to signer workflow, tag ref and digest, Enterprise Cloud
  for private repos, dependency-review, the dependency-graph SBOM export. Their one shared miss, unpinned actions, is covered by
  `github-actions-hardening` and `pins.py`.

- Our own `pull-requests` (`gh`) and `rulesets` skills (2026-11-28, the user): baseline agents
  without a skill (Opus, Haiku and DeepSeek v4.1 Flash) already got PR mechanics (review API with suggestions, `mergeStateStatus`,
  auto-merge, CODEOWNERS order, merge methods), rulesets (full JSON, bypass actors, tag rules,
  stuck "Expected" checks, `rules/branches/<b>`) and merge queues (`merge_group`) right. The
  process side is covered by the copied github-mcp-server pull-request skills. Revisit only if
  agents are seen failing at these.
- Our own releases-and-tags skill (2026-11-28, the user): baseline agents without a skill
  (Opus, Haiku and DeepSeek v4.1 Flash; the small models slipped on details listed under
  "Known small-model gaps") already got immutable releases (draft, upload, then publish; notes editable, assets and tag
  not), `gh release create --verify-tag`, `GITHUB_TOKEN`-created releases not starting
  `release: published` workflows, git-cliff `--latest --strip all` notes and a tag-on-main
  check right. Its one miss, unpinned actions, is covered by `github-actions-hardening`.

- `netresearch/github-project-skill@github-project` (branch protection, rulesets, merge
  blockers): partly CC-BY-SA-4.0, whose share-alike terms would complicate the bundle's
  licensing (2026-11-27).
- From awesome-copilot (2026-11-27): `conventional-commit` (superseded by `git-commit`),
  `github-release` (Keep a Changelog flow clashes with git-cliff and tag releases),
  `repo-standardizer` (its CI templates use unpinned actions with no `permissions:`),
  `lean-comments` (not GitHub-specific).
- From a skills.sh search (`npx skills find`, 2026-11-28) for the medium gaps:
  `wshobson/agents@github-actions-templates` (MIT, 18.7K installs: 19 unpinned actions, almost
  no `permissions:`), `trailofbits/skills@devcontainer-setup` (CC-BY-SA-4.0, the same
  share-alike problem as `netresearch`), `github/awesome-copilot@gh-cli` (overlaps the bundled
  `gh` skill). Nothing reputable found for OIDC, environments, GHCR, attestations,
  advisories, Projects v2 or GraphQL. `github-codespaces-efficiency` was copied.

## Packaging

- [ ] opencode plugin package under `opencode/`, if the HTTP skill catalog isn't enough.
- [ ] Codex manifest under `codex/`, only if Codex stops reading `.claude-plugin/plugin.json`.
