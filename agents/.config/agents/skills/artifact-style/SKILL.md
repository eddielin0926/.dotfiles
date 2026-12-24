---
name: artifact-style
description: Personal visual system for Artifacts — palette, typography, layout, tables, charts, code, and citations. Load before writing any artifact, alongside artifact-design, and apply these tokens and patterns in place of default styling choices. Use whenever publishing or updating an Artifact, building an HTML page, dashboard, report, or chart destined for claude.ai.
---

# Artifact Style

Two reference files carry the implementation. Read both and paste them, in order, at
the top of the artifact's `<style>`:

1. `references/tokens.css` — values. Edit this to change the look.
2. `references/patterns.css` — structure. Edit this to change behaviour.

There are no literals in `patterns.css` and no layout in `tokens.css`. Keep it that way.

These instructions take precedence over the default design calibration in `artifact-design`.
Load `artifact-design` as normal for *how much* design effort a request warrants — this skill
governs *what the result looks like*.

## House rules

These come from stated preference. Treat them as requirements, not defaults.

- **Quiet masthead.** Title, one standfirst line, one rule. No eyebrow labels, no badge or
  chip rows, no gradient banner, no metadata cluster. Header noise is the most common
  complaint — start the content almost immediately.
- **One column of content, always.** Even for comparisons. A comparison is a *table*, not
  two cards side by side. The only second track on the page is the TOC rail, which is chrome.
- **Right-hand TOC.** Sticky, scroll-spied, quiet. Collapses to a disclosure at the top below
  `--toc-break`. Any document with three or more `<h2>` sections gets one.
- **Wide article.** `--content-w` is 1020px and body text is 16px/1.65. Prose blocks cap at
  78ch so lines stay readable even though the column is wide.
- **Generous section separation.** `--s-8` (72px) above each `<h2>`, plus a top rule. The gap
  between sections is what makes a long document scannable.
- **Emphatic sans headings.** Heavy weights (`--fw-h*`), tight leading, negative tracking.
  Sans-serif throughout — never switch to a serif for headings.
- **Tables must fit.** Clean uppercase header, hairline rows, short cells. Never put a long
  description in a cell — move it to body text and leave a short label behind. `.table-wrap`
  scrolls as a safety net; needing it means the table is wrong.
- **Charts must fit.** `viewBox` + `width:100%` + `height:auto`. No fixed pixel widths.
- **Code must fit.** Keep sample lines under ~84 characters. A horizontal scrollbar on a code
  block means the sample is bad and should be rewritten — wrap the call, shorten the names,
  drop the inessential argument. Do not solve it with `white-space: pre-wrap`.
- **Cite sources.** Inline `<a class="cite" href="#ref-n">` markers resolving to a
  `<ol class="references">` at the end. Claims of fact, figures, and quoted material all get
  one. No invented citations — if there is no source, make the claim without a marker.

## Non-negotiables

Enforced by the platform, not by preference. Design around them.

- **Stylesheets** load only from `fonts.googleapis.com` (font files from `fonts.gstatic.com`).
  **Scripts** only from `cdnjs.cloudflare.com`, `cdn.jsdelivr.net/npm/`, `cdn.tailwindcss.com`,
  `code.jquery.com`. Everything else is blocked silently — no console error, just a page that
  renders wrong. Inline all other CSS/JS; embed other assets as `data:` URIs.
- **No `<!DOCTYPE>`, `<html>`, `<head>`, or `<body>` tags.** The file is wrapped at publish
  time. Write page content directly, with `<title>` and `<style>` at the top of the file.
- **Author CSS wins.** The injected reset (light `color-scheme`, zero body margin, 14px system
  font, off-white ground, `img{max-width:100%}`) sits in the head; your styles land after it
  and override at equal specificity. The one exception is `[hidden]{display:none!important}` —
  toggle visibility with `el.hidden`, never `style.display`.
- **~400px minimum width**, ≥16px side gutter, no horizontal body scroll.
- **≤16MB** rendered, `data:` URIs included.

## Token contract

The three-block structure in `tokens.css` is load-bearing, not decoration:

1. **Bare `:root`** — every token's first definition, light values. The default "system" theme
   stamps no attribute on the root element, so a token defined only inside a media query or a
   `[data-theme]` block resolves to nothing for most viewers.
2. **`@media (prefers-color-scheme: dark)` + `:root:not([data-theme="light"])`** — only the
   tokens that change. The `:not()` guard lets an explicit light choice beat a dark OS.
3. **`:root[data-theme="dark"]`** — the same dark values again. Without this, the in-viewer
   toggle cannot force dark on a light-OS machine.

Consequences: never hardcode a colour outside `tokens.css`; always paint `body` with
`var(--bg)` (a transparent body silently borrows the host theme); check contrast in **both**
themes, since mid-tone accents that pass on white often fail on near-black.

## Page skeleton

```html
<div class="page">
  <main class="article">
    <header class="masthead">
      <h1>Title</h1>
      <p class="standfirst">One sentence of context.</p>
    </header>
    <section><h2 id="s-one">First section</h2> … </section>
  </main>
  <nav class="toc" aria-label="Contents">
    <details class="toc-disclosure" open>
      <summary>Contents</summary>
      <h2>Contents</h2>
      <ol><li class="lvl-2"><a href="#s-one">First section</a></li></ol>
    </details>
  </nav>
</div>
```

The TOC is built and scroll-spied by a short `IntersectionObserver` script — generate the
list from the headings rather than hand-maintaining it.

## Ornament

Default to restraint. The failure mode to avoid is generic "tasteful SaaS landing page."

- Spacing comes from the `--s-*` scale. Arbitrary padding is a smell.
- **Borders over shadows.** No drop shadows — noise in dark mode, dated in light.
- **No decorative gradients.** A gradient is acceptable only when it encodes data.
- Radii are `--radius` or `--radius-sm`. No pills.
- **No emoji as UI.** Emoji belong in the favicon parameter, not in headings or bullets.
- One accent, marking one thing per view. Semantic colours for real status only. Everything
  else is greyscale.

## Charts

Use `--series-*` in order — the sequence stays distinguishable in both themes and under
common colour-vision deficiencies. Do not reorder; do not reach past `--series-6`. If a chart
needs seven categories, the chart is wrong.

Grid lines `--border`, tick labels `--text-3`, axis titles `--text-2`, inline legend above or
below the plot rather than a floating box. For anything beyond a simple chart, load the
`dataviz` skill and feed it these tokens as its palette.

## Checklist before publishing

- [ ] Both CSS files pasted; no hex values anywhere else in the file.
- [ ] `body` paints `var(--bg)`; all three theme blocks present.
- [ ] Dark verified via OS preference **and** via the explicit toggle.
- [ ] Renders at 400px with no horizontal body scroll; TOC collapsed correctly.
- [ ] No code block scrolls horizontally at full width.
- [ ] No table needs `.table-wrap` to scroll at full width.
- [ ] Every claim of fact carries a citation; every citation resolves.
- [ ] `<title>` is a short, distinctive noun phrase in the first 8KB.
