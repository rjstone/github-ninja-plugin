# Raw HTML in GitHub Markdown

## What github.com removes

github.com sanitizes rendered Markdown much harder than the GFM spec's tag filter (which only
escapes `<title> <textarea> <style> <xmp> <iframe> <noembed> <noframes> <script> <plaintext>`).
On github.com, also gone from the output:

- `<script>`, `<style>`, `<iframe>`, forms and inputs, event handlers (`onclick` ...).
- `style` and `class` attributes: no colors, fonts or custom layout.
- HTML comments `<!-- -->` and processing instructions `<?...?>`: hidden, so they work as
  invisible notes or markers.

What survives: structural tags such as `<div>`, `<p>`, `<a>`, `<img>`, `<table>`, `<details>`,
`<summary>`, `<picture>`, `<source>`, `<kbd>`, `<sub>`, `<sup>`, `<ins>`, `<br>`, plus `align`,
`width`, `height`, `alt`, `href`, `src`, `name` and similar plain attributes. Test anything else
in a preview before relying on it.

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

## Custom anchors

`<a name="my-anchor"></a>` makes a link target `#my-anchor`. It is not listed in the file's
outline and does not affect heading anchor numbering.
