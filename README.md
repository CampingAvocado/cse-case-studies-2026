# C++26 for Computational Scientists

Slides and example code for a 10-minute talk on C++26 reflection, shown through
a command-line parser for a simulation config (plus a short MPI datatype example).

## Build

```sh
nix develop            # typst, GCC 16, ImageMagick
make pdf               # -> build/slides.pdf (compiles and runs the CLI example first)
make watch             # live-recompile the PDF while editing
```

The MPI example is in its own shell, so you only download OpenMPI if you need it:

```sh
nix develop .#mpi
make check-mpi         # compile and run examples/make_mpi_struct_type.cpp on 2 ranks
```

## Layout

| Path        | Contents                                              |
|-------------|-------------------------------------------------------|
| `slides/`   | `slides.typ` (the deck), `lib.typ` (theme + helpers)  |
| `examples/` | compilable C++26 examples the slides quote from       |
| `build/`    | all generated output (gitignored, including the PDF)  |

See `AGENTS.md` for how the deck is written and checked.
