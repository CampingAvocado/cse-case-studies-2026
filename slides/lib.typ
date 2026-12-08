// Shared setup and helpers for the deck. Imported by slides.typ.
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

#let code-size = 17pt
#let accent-color = rgb("#eb811b") // metropolis primary

// Emphasised key term in running text.
#let key(body) = text(fill: accent-color, weight: "bold", body)
#let dim-color = luma(185)
#let marker-color = rgb("#fff176") // highlighter-pen yellow

// Source text of the region `// [slide:<region>]` ... `// [end]` in examples/<file>.
#let snippet-text(file, region) = {
  let lines = read("../examples/" + file).split("\n")
  let start = lines.position(l => l.trim() == "// [slide:" + region + "]")
  assert(start != none, message: "no region '" + region + "' in examples/" + file)
  let rest = lines.slice(start + 1)
  let end = rest.position(l => l.trim() == "// [end]")
  assert(end != none, message: "region '" + region + "' in examples/" + file + " has no // [end]")
  rest.slice(0, end).join("\n")
}

// A highlighted C++ listing of a region.
// - focus: snippet line numbers (1-based) that stay coloured; all other lines
//   are dimmed. `none` shows everything.
// - dim: snippet line numbers to dim (on top of `focus`).
// - marks: strings or regexes; every match gets a marker-pen background.
// - mark-lines: snippet line numbers whose whole text gets a marker-pen background.
// - keep: line ranges to show, e.g. ((1, 2), (6, 12)); gaps become "…" lines.
// - size: code size for this listing (default `code-size`).
#let code(file, region, focus: none, dim: (), marks: (), mark-lines: (),
    keep: none, size: none) = {
  show raw.line: it => {
    let shown = (focus == none or it.number in focus) and it.number not in dim
    let body = if shown { it } else { text(fill: dim-color, it.text) }
    let line-marks = if it.number in mark-lines { (regex("\\S(.*\\S)?"),) } else { () }
    let hits = (marks + line-marks).map(m => it.text.matches(m)).flatten()
    if hits.len() == 0 { return body }
    // Monospace: a match's position is its character offset times the glyph width.
    context {
      let cw = measure("x").width
      box({
        for h in hits {
          place(top + left, dx: h.start * cw - 0.1em, dy: -0.2em,
            rect(width: (h.end - h.start) * cw + 0.2em, height: 1.25em,
              fill: marker-color, radius: 0.15em))
        }
        body
      })
    }
  }
  show raw: set text(size: if size == none { code-size } else { size })
  codly(
    languages: codly-languages, display-name: false, display-icon: false,
    zebra-fill: none, inset: (x: 0.32em, y: 0.2em),
    ranges: keep, smart-skip: keep != none, skip-line: none,
  )
  raw(snippet-text(file, region), lang: "cpp", block: true)
}

// Step-through of one listing: one PDF page per entry in `steps`.
// Each step is an array of line numbers, or none for the plain full listing.
// On each page the current step's lines get a marker-pen background, lines of
// earlier steps stay coloured, and lines that only later steps cover are dimmed.
#let code-steps(file, region, steps) = {
  let lines(ss) = ss.filter(s => s != none).flatten()
  for (i, cur) in steps.enumerate() {
    let seen = lines(steps.slice(0, i + 1))
    let dim = if cur == none { () } else {
      lines(steps.slice(i + 1)).filter(l => l not in seen)
    }
    let marked = if cur == none { () } else { cur }
    only(i + 1, code(file, region, dim: dim, mark-lines: marked))
  }
}

// Program output captured by `make check` into build/<name>.txt, styled as a
// terminal. Several names are shown one after another.
#let output(..names, size: 14pt) = {
  let txt = names.pos().map(n => read("../build/" + n + ".txt").trim()).join("\n\n")
  show raw: set text(size: size, fill: luma(235))
  block(fill: rgb("#23373b"), inset: 0.8em, radius: 0.32em, width: 100%,
    no-codly(raw(txt, block: true)))
}

#let setup(body) = {
  show: codly-init.with()
  show raw: set text(size: code-size)
  body
}
