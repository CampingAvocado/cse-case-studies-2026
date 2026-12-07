// Shared setup and helpers for the deck. Imported by slides.typ.
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *

#let code-size = 18pt
#let dim-color = luma(185)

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

// A highlighted C++ listing of a region. `focus`: snippet line numbers (1-based)
// that stay coloured; all other lines are dimmed. `none` shows everything.
#let code(file, region, focus: none) = {
  show raw.line: it => {
    if focus == none or it.number in focus { it } else { text(fill: dim-color, it.text) }
  }
  codly(languages: codly-languages, display-name: false, display-icon: false, zebra-fill: none)
  raw(snippet-text(file, region), lang: "cpp", block: true)
}

// Step-through of one listing: one PDF page per entry in `steps`.
// Each step is a focus array (see `code`), or none for the full listing.
#let code-steps(file, region, steps) = {
  for (i, focus) in steps.enumerate() {
    only(i + 1, code(file, region, focus: focus))
  }
}

// Program output captured by `make check` into build/<name>.txt.
#let output(name) = no-codly(raw(read("../build/" + name + ".txt"), block: true))

#let setup(body) = {
  show: codly-init.with()
  show raw: set text(size: code-size)
  body
}
