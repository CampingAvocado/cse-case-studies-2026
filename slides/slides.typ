#import "lib.typ": *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(title: [Reflection for C++26]),
)
#show: setup

#title-slide(extra: text(size: 0.8em)[
  W. Childers, P. Dimov, D. Katz, B. Revzin, A. Sutton, F. Vali, D. Vandevoorde:
  _Reflection for C++26_ (P2996), isocpp.org
])

== The problem

#code("cli11_before.cpp", "before")

== Reflection in C++26

#let row(syntax, body, paper) = (
  { show raw: set text(size: 21pt); raw(syntax, lang: "cpp") },
  body,
  text(size: 0.6em, fill: gray, paper),
)
#v(1fr)
#grid(
  columns: (auto, 1fr, auto),
  column-gutter: 1.2em,
  row-gutter: 1.1em,
  align: (right + horizon, left + horizon, right + horizon),
  ..row("^^x", [_Reflect_ `x` (type, member, function, namespace, …) into a #key[value] of type `std::meta::info`], [P2996]),
  ..row("[: r :]", [_Splice_ a reflection #key[back into code], the inverse of `^^`: \
    #box[`[:^^x:]`] is `x` again], [P2996]),
  ..row("template for", [_Expand_ the loop body #key[once per element] at compile time, each with its own type], [P1306]),
  ..row("[[=v]]", [_Annotate_ a declaration with #key[typed metadata], visible only through reflection], [P3394]),
)
#v(1fr)
`std::meta::info` exists #key[only at compile time]: no runtime metadata.
#v(0.5fr)

== One source of truth

#code-steps("cli_parser.cpp", "config", ((8, 9, 10, 11, 12), (1, 2, 3, 4, 5, 6)))

== Generic `add_options`

#v(1fr)
#code-steps("cli_parser.cpp", "parse", (
  none,             // overview: same signature as the CLI11 version
  (4, 5, 6),        // members of T (access_context, define_static_array)
  (5, 6, 13),       // template for: body expanded per member
  (7, 8, 9),        // annotations + compile-time check
  (10, 11),         // extract help text, member name
  (12,),            // splice: cfg.[:m:] is cfg.dt, cfg.steps, ...
))
#v(1fr)

== Putting it together

#let ann = regex("\[\[=Help\{[^}]*\}\]\]")
#code("cli_parser.cpp", "config", size: 12.5pt,
  keep: ((1, 2), (6, 12)),
  marks: (ann,))
#code("cli_parser.cpp", "parse", size: 12.5pt,
  keep: ((1, 2), (5, 6), (10, 10), (12, 14)),
  marks: ("typename T", "T& cfg", "template for", "^^T", "[:m:]"))

== Running it

#code("cli_parser.cpp", "main", size: 14pt)
#output("cli_help", "cli_run", size: 12.5pt)

== Also in C++26

#grid(
  columns: (1.3fr, 1fr),
  column-gutter: 2em,
  [
    - `std::execution`: senders/receivers for async and heterogeneous work
    - `std::linalg`: BLAS-style linear algebra on `mdspan`
    - `std::simd`: portable data-parallel types
    - Contracts: `pre`, `post`, `contract_assert`
    - `#embed`: include binary data at compile time
  ],
  [
    *Try reflection today*
    - GCC 16:\ `g++ -std=c++26 -freflection`
    - Compiler Explorer (godbolt.org)
  ],
)
