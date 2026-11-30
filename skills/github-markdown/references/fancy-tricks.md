# Fancy tricks: color, layout and motion without CSS

For when someone asks for a "hack": colors, styled text, multi-column layout or animation in a
README or comment. github.com strips CSS, `class`, `style` and all script (see
[html.md](html.md)), so every trick here goes through something GitHub renders itself:
images, MathJax, Mermaid or plain HTML attributes. Prefer plain Markdown unless the user asks.
Each trick costs accessibility or portability; say which when you use it.

## Color

| Want | Trick | Notes |
|---|---|---|
| Colored text | `$\color{red}{\text{warning}}$` (MathJax) | Renders as math: not searchable, odd spacing, read as math by screen readers. Also `\color{#0969DA}`. `\colorbox` is blocked ("macros are not allowed"), so there is no background color. |
| Red and green lines | a ```` ```diff ```` block; lines starting with `+` or `-` | Code-block font; meant for diffs. |
| Colored boxes and blocks | a Mermaid diagram with `style A fill:#f9f,stroke:#333` or `classDef` | A diagram, not text; fine for charts and status boards. |
| Colored callouts | the five alerts (`> [!NOTE]` ...) | The only text color GitHub supports directly. |
| Highlight | `<mark>text</mark>` | GitHub's highlight color only: bright yellow in light mode, a dim tint in dark mode. |
| Color swatch | `` `#ff0000` `` | Issues, PRs and discussions only. |
| Any color, any font | an image (PNG or SVG banner, a shields.io badge) | Give it `alt` text. Use `<picture>` for separate dark and light versions. |

## Fonts and type

- No font family or size control in HTML. Built in: headings, `<small>`, `<sub>`, `<sup>`,
  bold, italic, strikethrough, and monospace from `<code>`, `<kbd>`, `<samp>`, `<tt>`.
- MathJax fonts and sizes inside `$...$`: `\mathbb{R}`, `\mathcal{A}`, `\mathfrak{g}`,
  `\texttt{x}`, `\mathsf{x}`, `\large` up to `\Huge`.
- Unicode styled letters (𝓼𝓬𝓻𝓲𝓹𝓽, 𝔣𝔯𝔞𝔨𝔱𝔲𝔯, 𝙢𝙤𝙣𝙤) are plain text and always render, but
  screen readers spell them out or skip them and search cannot find them. Avoid them for
  anything important.

## Layout

- **Columns and grids**: an HTML `<table>` (tables nest inside `<td>`), with `width`, `align`,
  `valign`, `colspan`, `rowspan`. GitHub's stylesheet always draws borders and striping;
  borderless tables are not possible.
- **Side-by-side image and text**: `<img align="right">` (see "Floating an image" in html.md).
- **Menus and accordions**: nested `<details>` blocks.
- **Centered hero section**: `<div align="center">` around an image, a heading and badges.

## Motion and live content

- **Animated SVG** in an `<img>` (or `![]()`): CSS and SMIL animation inside the SVG file play;
  its scripts never run. This is how "typing" banners work. Keep the file small.
- **Animated GIF, WebP or APNG**: work as images. Mind file size and motion sensitivity.
- **Live images** from an outside server (stats cards, "now playing", counters): GitHub fetches
  images through its caching image proxy, so updates show up late and every reader's request
  hides their IP from the server.
- **Theme-aware art**: `<picture>` with `prefers-color-scheme` sources swaps images between
  dark and light mode.

## Never possible

JavaScript, forms, `<iframe>` and other embeds, CSS of any kind, positioning beyond `align`
and floats, custom fonts, and background colors on text or blocks (other than an image).
