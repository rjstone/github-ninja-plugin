# Autolinks, references and mentions on GitHub

## Where they work

Issue, PR, discussion and commit-message text. **Not** in repo files (README.md included) or
wikis, which only autolink bare URLs (`https://...`, `www....`): there, write explicit links.
Everywhere, write URLs as `[label](url)` or `<url>`, not bare (see the Links row in SKILL.md).

## Forms

| Write | Links to |
|---|---|
| `#26`, `GH-26` | issue or PR 26 in this repo |
| `owner/repo#26` | issue or PR in another repo |
| full 40-char SHA, or a 7+ char prefix | commit in this repo |
| `user@sha`, `owner/repo@sha` | commit in a fork or another repo |
| issue, PR or commit URL | shortened to the forms above |
| `https://github.com/o/r/labels/name` | label chip (same repo only; not if the name has a `.`) |
| `` `#0969DA` ``, `` `rgb(9,105,218)` ``, `` `hsl(212,92%,45%)` `` | color swatch (issues, PRs, discussions only; no spaces inside the backticks) |

Only these forms link: prefixed forms such as `pr#3` or `issue#1` stay plain text.
Custom autolinks (JIRA keys and so on) work only if a repo admin configured them.

**Create the target first.** A reference links only if the issue or PR (in that repo, for
`owner/repo#N`) already exists when the comment is posted or the commit is pushed. Creating it
later does not link the earlier text, so open the issue before writing `#N` or `Closes #N`.

## Behavior to expect

- A reference that is the whole text of a list item unfurls to the title and state.
- Linking an issue or PR creates a backlink on the target. Use
  `https://redirect.github.com/...` instead of `https://github.com/...` to avoid it (not on
  `ghe.com` data-residency hosts).
- `@user` and `@org/team` notify them (only if they can read the repo); editing a mention into
  a comment also notifies. Backtick any `@` text that is not a person to notify.

## Keywords

- In a PR body, a commit message in the PR, or a commit pushed to the default branch: `close`, `closes`, `closed`, `fix`,
  `fixes`, `fixed`, `resolve`, `resolves`, `resolved` + `#N` or `owner/repo#N` closes the issue
  on merge. One keyword covers a comma-separated list on the same line: `Closes #1, #2` (spaces
  around the comma are fine).
  Anything else ends the list: `Closes #1 and #2` closes only #1, a doubled comma drops the
  next issue, and a keyword after the references (`#1, #2 closes them`) closes none.
- `Duplicate of #N` as a comment marks a duplicate.
