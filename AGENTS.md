# AGENTS.md

A 10-minute talk on C++26 (reflection) for computational scientists who use C++
daily. The deliverable is `build/slides.pdf`, built with Typst + Touying
(metropolis theme, light) + Codly. Toolchain is pinned in `flake.nix`; run
everything inside `nix develop` (or prefix with `nix develop -c`).

The slides only cover the C++26 concepts. The presenter explains general C++
(`constexpr`, `consteval`, templates) out loud, and writes all speaker notes.

## The render loop

The PDF is what the audience sees. The Typst source only describes it, so you
judge a change by looking at the rendered result:

1. Edit `slides/slides.typ` (or `slides/lib.typ`, `examples/*.cpp`).
2. `make png` writes one PNG per PDF page to `build/png/slide-NN.png`.
3. View the PNG of every page you changed. Check that the content fits on the
   page, the code doesn't wrap, the right lines are dimmed in each step, and
   nothing is clipped.
4. After structural changes, run `make sheet` and view `build/sheet.png`
   (all pages tiled) to check the deck as a whole.

You're done when every page you changed has been viewed and looks right.

Overflow doesn't cause an error: Touying puts the extra content on a new page. An
unexpected page count in `build/png/` means something overflowed.

## Code on slides

Slides quote code from `examples/*.cpp`, never from pasted text. Mark a region
in the C++ source:

```cpp
// [slide:parse]
...code...
// [end]
```

Then use the helpers from `slides/lib.typ`:

- `#code("cli_parser.cpp", "parse")` shows the whole region.
- `#code("cli_parser.cpp", "parse", focus: (4, 5))` dims every line except 4 and 5.
- `#code-steps("cli_parser.cpp", "parse", (none, (4, 5), (9,)))` walks through
  the listing: one PDF page per step, with the listing in the same place on
  each. This is the default way to explain code.
- `code()` also takes `marks` (strings/regexes drawn with a marker-pen
  background), `keep` (line ranges; gaps become "…") and `size`. See `lib.typ`.
- `#output("cli_help")` shows `build/cli_help.txt`, real program output produced
  by `make check` (see the `Makefile` for which outputs exist).

Focus line numbers count from the first line of the region, so check them in the
PNGs after editing the region. Code is 17pt (`code-size` in
`lib.typ`), which fits about 66 characters per line; wrapped lines are the most common
layout fault. Adjust it as slides need.

The examples must compile and run: `make check`.

## Gotchas

- Flakes only see files tracked by git, so `git add` new files before
  `nix develop` will pick them up.
- Typst runs with `--root .` so that `slides/` can read `examples/` and
  `build/`. Paths in `lib.typ` are relative to `slides/`.
- Content placed in `slides.typ` outside any slide (including Codly config
  calls) creates an empty page. Keep configuration in `lib.typ`'s `setup` or
  inside the helpers.
- GCC 16 reflection specifics (`-std=c++26 -freflection`):
  - type splices used as template arguments need `typename [: ... :]`.
  - annotation values must be structural constants, and pointers to string
    literals are rejected (GCC only reports it at `meta::extract`). Store text
    in a `char` array member, as `Help` in `cli_parser.cpp` does.

## Outline

A first outline lives in `notes/outline.md`. That folder is gitignored and the
outline is only a starting point. The presenter refines the content one slide
at a time.
