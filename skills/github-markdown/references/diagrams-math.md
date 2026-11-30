# Diagrams, math and code fences on GitHub

All of these render in `.md` files, issues, PRs, discussions and wikis. Other renderers mostly
show them as plain code blocks.

## Diagrams and maps (fence language decides)

| Fence | Renders |
|---|---|
| `mermaid` | Mermaid diagram (flowchart, sequence, pie, ...). A block holding only `info` shows the Mermaid version GitHub runs. |
| `geojson`, `topojson` | Interactive map |
| `stl` | 3D model viewer (ASCII STL) |

## Math (MathJax)

- Inline: `$x^2$`, or `` $`x_1 * y_1`$ `` when the expression contains Markdown characters.
- Block: `$$...$$` on its own line(s), or a ```` ```math ```` fence (no `$$` needed).
- A literal `$` inside an expression: `\$`. Outside one but on the same line:
  `<span>$</span>`.
- In `.md` files, text right before an inline-started `$$` block needs a line break (`\`).

## Code fences

- Highlighting uses Linguist language names (`ruby`, `sh`, `powershell`). Use lower-case names
  if the file also builds on GitHub Pages (Jekyll).
- Show a fence inside a fence by using a longer one outside (four backticks around three).
- Indented (non-fenced) code inside a list item needs eight spaces.
