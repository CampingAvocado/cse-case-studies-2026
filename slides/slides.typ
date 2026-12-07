#import "lib.typ": *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [C++26 for Computational Scientists],
    subtitle: [Reflection in practice],
  ),
)
#show: setup

#title-slide()

== Scaffold check: full listing

#code("cli_parser.cpp", "config")

== Scaffold check: step-through

#code-steps("cli_parser.cpp", "config", (none, (1, 2, 3, 4), (7, 8, 9)))

== Scaffold check: output

#output("cli_help")
