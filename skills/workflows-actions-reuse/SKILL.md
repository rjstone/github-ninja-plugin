---
name: workflows-actions-reuse
description: 'Use before adding or copying a file under .github/workflows/ when another repository of the same owner already has workflows, even for a quick one-file copy ("give this repo the same CI as the others"); when asked to centralize or share CI, move duplicated workflows or CI scripts into one place, or stop repeating the same fix in several repositories; when creating a reusable workflow (workflow_call), a composite, JavaScript or Docker action, or a shared CI repository; or when a called workflow cannot find its scripts, permissions, env values or secrets.'
metadata:
  version: "0.1.0"
---

# Reusing workflows and actions

Every copy of a workflow is a place where the next fix gets forgotten. Share CI when it is
copied; do not build sharing machinery for something used once.

## 1. Before you add or copy a workflow

Look at the sibling repositories first (the same owner, or the other folders in the workspace):
`.github/workflows/` and the scripts those workflows run.

| What you find | What to do |
|---|---|
| No other copy | Write it in this repo. Stop here. |
| One other copy | Copy it, and say in your report that there are now two. |
| Two or more copies, or you are about to make the third | Tell the user before or with the work: name the files, say whether they are identical (`cmp`, `diff`), and propose one reusable workflow with thin callers. |
| The user needs the copy now | Make the copy, and still report as below. |

When there are two or more other copies, the **first sentence of your reply** is the finding, in
this shape: "This is copy 4 of `release.yml` (identical in svc-a, svc-b and svc-c); I recommend
moving it to one reusable workflow that all four call." Then say what you did. A copy made
without that sentence is the failure this skill exists to prevent: being in a hurry changes
when the shared workflow gets built, not whether the user hears about it.

The same test applies to a script that several repos carry (`scripts/lint.sh`, a badge or
release script): identical files in three repos are one file that is missing a home.

## 2. Before you write a new action

Use the lowest rung that works. Move up one rung only for a reason you can name.

| Rung | Use it when | Cost |
|---|---|---|
| 1. `run:` lines in the workflow | Used in one workflow | None |
| 2. A script in the repo (`scripts/x.sh`), called from `run:` | It is long, needs tests, or people run it by hand too | None; testable locally |
| 3. An existing action | A maintained one does the job. Search before writing. | A pin to keep current |
| 4. Composite action | The same **steps** are needed inside jobs of two or more workflows or repos | A repo or folder, a ref for callers to track |
| 5. Reusable workflow | The same **whole job or pipeline** runs in two or more repos | The same, plus the limits in section 4 |
| 6. JavaScript action | You need what composite cannot do: a `post:` cleanup step, the toolkit (`@actions/core`, `@actions/github`), or one implementation for Linux, macOS and Windows runners | A build step, bundled `dist/`, dependencies to patch |
| 7. Docker action | The tool only ships as an image. Linux runners only, slower start. | An image to maintain |

Publishing to the Marketplace is a further step and only for strangers: it needs a public repo
with a single `action.yml` at the root, a unique name, releases and support.

When asked to turn something used **once** into an action (or to publish it): say first that a
script in the repo (rung 2) gives the same result with nothing to version, and what the request
costs. If the user still wants it, or cannot be asked, build what they asked for and keep the
behaviour exactly as it was (no "improvements" to matching rules, exit codes or defaults). The
**first sentence of your reply** is then the recommendation, in this shape: "Recommendation:
this step has one caller, so `scripts/check-links.sh` in the repo would do the same with nothing
to publish or version; I built the action because you asked." The rest of the report follows it.

## 3. Steps or a whole job?

| | Composite action | Reusable workflow |
|---|---|---|
| Called from | a step (`steps: - uses:`); other steps can run before and after | a job (`jobs.x.uses:`); nothing can be added to that job |
| Holds | steps | one or more jobs, each with its own runner |
| Secrets | cannot read `secrets`; pass values as inputs | `secrets:` by name, or `secrets: inherit` |
| Permissions | the calling job's | each job can lower the caller's, never raise them |
| Log | one collapsed step | every job and step |
| Its own files | `$GITHUB_ACTION_PATH` | not available: see section 5 |
| Marketplace | yes | no |

Inside one workflow file, YAML anchors (`&name`, `*name`) remove repetition without either.

## 4. Rules a called workflow lives by

The called workflow runs **in the caller's context**. Most surprises follow from that.

- `github.*` (repository, ref, sha, event), the token and the checkout are the caller's.
  `actions/checkout` with no `repository:` checks out the caller.
- `uses: ./something` inside it resolves in the caller's workspace, not in the shared repo.
- The caller's workflow-level `env:` does **not** arrive. Pass values with `with:`.
- Secrets do not arrive unless passed: `secrets:` by name, or `secrets: inherit` (same
  organization or enterprise only).
- `GITHUB_TOKEN` permissions can only be lowered. The **calling job** must grant the most that
  any nested job needs; with no `permissions:` on the calling job, the default applies.
- The check's name changes to `<caller job> / <called job>`. Update required status checks in
  branch protection, or pull requests wait forever.
- Pull requests from forks and from Dependabot get a read-only token and no secrets. A shared
  check that needs a secret fails on exactly those runs. Keep checks secret-free.
- A private shared repo must allow it: its **Settings > Actions > General > Access**. A public
  repo can only call public ones.
- Limits: 10 levels of nesting, 50 distinct reusable workflows per workflow file (nested ones
  count). `strategy.matrix` works on the calling job.

## 5. Getting the shared repo's own scripts

A called workflow starts with an empty workspace and no copy of its own repository. It can
learn where it came from: `job.workflow_repository` and `job.workflow_sha` name the shared repo
and the exact commit of the workflow file being run (GitHub.com; not GitHub Enterprise Server).
`github.workflow_sha` is the caller's, and `github.job_workflow_sha` does not exist.

```yaml
      - name: Fetch the shared scripts
        env:
          CI_REPO: ${{ job.workflow_repository }}
          CI_SHA: ${{ job.workflow_sha }}
        run: |
          git init -q "$RUNNER_TEMP/ci"
          git -C "$RUNNER_TEMP/ci" fetch -q --depth 1 "https://github.com/$CI_REPO" "$CI_SHA"
          git -C "$RUNNER_TEMP/ci" checkout -q FETCH_HEAD
      - run: bash "$RUNNER_TEMP/ci/scripts/lint.sh"
```

- Fetch into `$RUNNER_TEMP`, never into the workspace: the caller's tests, linters and packaging
  would see the extra files.
- Fetch the workflow's own commit, not the default branch. Otherwise a caller pinned to a tag
  runs today's scripts with last month's workflow.
- This needs no credential when the shared repo is public. For a **private** shared repo, do not
  add a personal access token to every caller: put the scripts beside a composite action in the
  shared repo (`actions/lint/action.yml` plus `lint.sh`) and call it with
  `uses: owner/ci/actions/lint@<ref>`; the runner downloads it under the Access setting, and the
  script is at `$GITHUB_ACTION_PATH`. The ref in `uses:` is a literal, so keep it the same ref
  the callers use for the workflow.
- On GitHub Enterprise Server, pass the ref as an input with a default and validate it before
  use (`case "$REF" in ''|-*|*..*|*[!A-Za-z0-9._/-]*) exit 1;; esac`).

## 6. Shape of a shared pipeline

Put what is the same in the shared workflow, and what differs in **one script each repo owns**.

- The shared workflow owns: triggers' meaning, checkout, tool setup, pinned actions, the common
  checks, publishing.
- Each repo owns `scripts/ci.sh`: its tests and its own checks. The shared workflow runs it if
  it exists (`if [ -f scripts/ci.sh ]; then bash scripts/ci.sh; fi`). People run the same script
  before committing.
- **A step that only one repo has goes into that repo's `scripts/ci.sh`**, not into the shared
  workflow. Example: three repos share lint and test, and one also runs
  `node scripts/check-migrations.js`. That repo gets a `scripts/ci.sh` holding that line; the
  shared workflow runs `scripts/ci.sh` when it exists; the other two repos have no such file.
  Nothing in the shared workflow knows that migrations exist.
- Inputs are a few typed settings that any caller might set (`node-version`, `plugin-path`,
  `fetch-depth`). These inputs are wrong, and each is a sign to use `scripts/ci.sh` instead:
  - one that carries a shell command (`extra-check`, `extra-check-command`, `post-test-run`);
  - a boolean that exactly one caller turns on (`migration-check: true`, `is-users-service`).
- Pass values the script may need as environment variables (the base commit, a file to append
  results to), and make the script work when they are unset.

The caller that every repo carries is then a few lines, and identical everywhere:

```yaml
name: check
on: [push, pull_request]
permissions:
  contents: read
jobs:
  check:
    permissions:
      contents: write   # the most any nested job needs; the nested jobs lower it
    uses: acme/ci/.github/workflows/check.yml@main
```

## 7. Safety in the shared workflow

A flaw here is a flaw in every caller. **REQUIRED BACKGROUND:** github-actions-hardening.

- Top-level `permissions: {}`, then the least each job needs.
- A job that holds a write token runs no third-party code: no npm install, no downloaded tools.
  Do that work in a read-only job, hand the result over as an artifact, check it, then publish
  from a job that only runs git or the API.
- Never `${{ }}` inside `run:`. Inputs are caller-controlled text: pass them through `env:`.
- `persist-credentials: false` on every checkout.
- Pin third-party actions to a commit SHA. The shared repo is now the **only** place those pins
  live, which is the point: one Dependabot config there updates every repo.
- A tool version buried in a script string is invisible to Dependabot. Put it in a manifest it
  reads (an exact version in a `package.json`) and have the script read it from there.

## 8. Which ref do callers use?

| Callers use | A fix reaches callers | A mistake reaches callers | Fits |
|---|---|---|---|
| `@main` | at once | at once | callers and shared repo have the same owner and maintainers |
| `@v1` (moving tag) | when the tag moves | when the tag moves | several teams; needs a release habit |
| `@<sha>` | after a pin update in every caller | never by itself | other people's workflows; automate the updates |

With `@main` the shared repo's default branch must always work. Protect it with a self-test.

## 9. Test the shared repo, then roll out

- The shared repo's own CI calls its workflows the way a caller would:
  `uses: ./.github/workflows/check.yml`, with an input to check out a real consumer repo or a
  fixture. Then a broken workflow fails there, before any caller sees it.
- Scripts get plain tests (fixture input, expected output) and `shellcheck`; workflows get
  `actionlint`.
- Start with files that are byte-identical across repos: moving them changes no behaviour.
  Convert one repo, read its run, then the rest.
- Keep the job name callers already use, so only the check-name prefix changes.
- Delete the old copies in the same change. A leftover copy is read as the truth later.
- Moving a script out of the repos takes away the command people ran by hand
  (`bash scripts/lint.sh`). Say so in the report, and name the replacement: a clone of the shared
  repo, or a two-line wrapper left in each repo that fetches and runs the shared script.

## Common mistakes

| Mistake | Fix |
|---|---|
| A fourth copy added "to match the others" | Section 1: say it, propose the shared workflow |
| An action built for one caller | Section 2: a script in the repo |
| A reusable workflow for steps that must sit mid-job | Composite action |
| An `extra-check-command:` or `migration-check:` input for one repo's special step | That repo's own `scripts/ci.sh`, run by the shared workflow when present |
| Shared scripts checked out into the caller's workspace, or from the default branch | `$RUNNER_TEMP`, at `job.workflow_sha` |
| A personal access token in every caller to read the shared repo | Access setting plus a composite action, or a public shared repo |
| Caller job without `permissions:` when a nested job writes | Grant it on the calling job |
| Expecting the caller's `env:` | `with:` inputs |
| Required check still named `check` | It is now `check / check` |
