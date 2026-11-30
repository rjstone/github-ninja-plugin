# Raw HTML in GitHub Markdown

## What github.com removes

**No JavaScript of any kind runs**: no `<script>`, event handlers, `javascript:` URLs,
`<iframe>`, `<object>`, `<embed>` or inline `<svg>`. For anything interactive, link to a
GitHub Pages site.

github.com sanitizes rendered Markdown much harder than the GFM spec's tag filter (which only
escapes `<title> <textarea> <style> <xmp> <iframe> <noembed> <noframes> <script> <plaintext>`).
github.com then runs an allow-list sanitizer (its public basis is `html-pipeline`'s
`SanitizationFilter`; production may differ slightly, so preview anything unusual):

- **Tags not on the list are removed but their text is kept**: `<center>`, `<font>`, `<u>`,
  `<button>`, forms and `<input>`, `<svg>`, `<style>` ... `<script>` is removed with its content.
- **Attributes not on the list are removed**: `style`, `class`, event handlers (`onclick` ...).
  So no colors, fonts or CSS layout.
- **Unsafe URLs are removed**: `href` keeps `http`, `https`, `mailto` and relative links (no
  `javascript:`); `img src` keeps only `http`, `https` and relative (no `data:` images).
- `<li>` outside a list and table cells outside a `<table>` lose their tag.
- HTML comments `<!-- -->` and processing instructions `<?...?>` are hidden, so they work as
  invisible notes or markers.

Tags kept: `h1`-`h6 p div span br hr a img picture source b i strong em s strike del ins sub sup
mark small abbr kbd code pre samp var tt q blockquote cite dfn time ruby rt rp ul ol li dl dt dd
table caption thead tbody tfoot tr th td details summary figure figcaption bdo wbr`.

Plain attributes kept on any of them include `align`, `width`, `height`, `alt`, `title`,
`name`, `lang`, `dir`, `colspan`, `rowspan`, `open`, `media`, `aria-label`; plus `href` on `a`,
`src` on `img`, `srcset` on `source`.

## Markdown inside HTML

Markdown inside a block HTML element renders only after a blank line following the opening tag
(and before the closing tag):

```markdown
<div align="center">

# Title

</div>
```

## Collapsed sections

```markdown
<details>
<summary>Install on Windows</summary>

Steps in **Markdown** here (the blank line above matters).

</details>
```

`<details open>` starts expanded.

## Dark and light mode images

```markdown
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.png">
  <img src="assets/logo-light.png" alt="Project logo" width="200">
</picture>
```

The `<img>` is the fallback for light mode and for other renderers.

## Centering and sizing

- Center with `<p align="center">` or `<div align="center">` (CSS is stripped).
- Size images with `<img width="...">`; Markdown `![]()` cannot set a size.

## Floating an image

`align="left"` or `align="right"` on an `<img>` floats it, and the following text wraps around
it (on other tags `align` only aligns text). `hspace="10"` adds side spacing. `<br clear="all">`
(or `left`, `right`) stops the wrap so the next heading starts below the image. Keep floated
images small: text beside them gets cramped on phones.

```markdown
<img src="assets/logo.png" align="right" width="120" hspace="10" alt="Project logo">

Text here wraps to the left of the logo.

<br clear="right">
```

## Custom anchors

`<a name="my-anchor"></a>` or `id="my-anchor"` on an allowed tag makes a link target
`#my-anchor` (GitHub stores it as `user-content-my-anchor`, and `#my-anchor` still jumps there).
`<a name>` is the documented form. Neither is listed in the file's outline or affects heading
anchor numbering.
