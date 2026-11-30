---
name: github-markdown
description: 'Use only when a GitHub-specific Markdown question comes up, usually while editing a repo''s root README.md, an issue or PR template, or an issue, PR or comment body: alerts, footnotes, task lists, heading anchors, #123 and SHA autolinks, @mentions, closing keywords, <details>, <picture> for dark mode, raw HTML that GitHub strips, Mermaid, math. Not needed for plain Markdown.'
metadata:
  version: "0.2.1"
---

# GitHub Markdown

Plain CommonMark is assumed knowledge. This covers only what github.com adds or changes.

## GFM or plain Markdown?

Go down the list and stop at the first match:

1. The user, AGENTS.md or CLAUDE.md says which to use: do that.
2. The repo's root `README.md`: use GitHub features where they help.
3. Text shown only on github.com (issue and PR bodies, comments, discussions, release notes,
   `.github/ISSUE_TEMPLATE/*`, `.github/pull_request_template.md`): use GitHub features.
4. Any other Markdown file (`docs/`, `CHANGELOG.md`, `AGENTS.md`, `SKILL.md`, anything a site
   generator or another tool renders): tables, strikethrough, task lists and bare URLs only.
   No alerts, footnotes, Mermaid, math, `<details>` or other github.com-only features.

Creating a new README or template under rule 2 or 3 with nothing under rule 1: write it with
GitHub features and ask the user in one line whether that is OK.

## Quick reference (github.com only unless noted)

| Feature | Syntax and gotchas |
|---|---|
| Alerts | `> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]` on the first quote line. One or two per page, not nested. |
| Footnotes | `text[^1]` and `[^1]: note` anywhere; rendered at the bottom. Not in wikis. |
| Heading anchors | Lowercase; **every word kept**; each space becomes `-`; other punctuation dropped (so ` & ` leaves `--`); formatting markers removed; non-ASCII letters kept; repeats get `-1`, `-2`. `## Use a _CLI_ & the API, v2!` is `#use-a-cli--the-api-v2`. |
| Line breaks | In `.md` files a single newline is not a break: end the line with `\` (visible). Avoid two trailing spaces, which work but are invisible in most editors. In issues, PRs and comments a newline is a break. |
| Links | Write `[label](url)`. Use `<https://...>` only when the label should be the URL itself. Never leave a bare URL, even where GitHub would autolink it. |
| Underline, sub, sup | `<ins>`, `<sub>`, `<sup>` |
| Relative links | Resolve against the current branch; `/` starts at the repo root. Prefer them for repo files and images. |
| Task lists (all renderers) | `- [ ]`, `- [x]`; escape a leading paren: `- [ ] \(Optional)`. |
| Tables (all renderers) | Blank line before; `---` per column; escape `\|`, even inside code spans. |

## References, mentions and keywords

- `#26`, `GH-26`, `owner/repo#26`, a full SHA and `owner/repo@sha` autolink **only in issues,
  PRs, discussions and comments**. In repo files and wikis they are plain text: write explicit
  links.
- `@name` and `@org/team` notify people. Put non-user `@` text (`@types/node`, npm scopes) in
  backticks.
- `Closes #N` (also close/fix/resolve in any tense) in a PR body closes the issue on merge.

## More detail

- Raw HTML, what github.com strips, `<details>`, `<picture>`, centering and image sizing:
  [references/html.md](references/html.md)
- Mermaid, maps, STL, math, code fences: [references/diagrams-math.md](references/diagrams-math.md)
- All autolink forms, unfurling, backlinks, label chips, color chips:
  [references/autolinks.md](references/autolinks.md)
- Color, styled text, multi-column layout or animation without CSS (MathJax, Mermaid,
  animated SVG): [references/fancy-tricks.md](references/fancy-tricks.md)
