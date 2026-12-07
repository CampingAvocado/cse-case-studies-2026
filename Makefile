# Run inside `nix develop` (check-mpi: `nix develop .#mpi`).
CXX      ?= g++
CXXFLAGS := -std=c++26 -freflection -Wall -Wextra
TYPST    := typst compile --root .
DECK     := slides/slides.typ
OUTPUTS  := build/cli_help.txt build/cli_run.txt

.PHONY: pdf png sheet check check-mpi watch clean

pdf: build/slides.pdf

build/slides.pdf: slides/*.typ examples/*.cpp $(OUTPUTS)
	$(TYPST) $(DECK) $@

# One PNG per PDF page; the directory is wiped so stale pages never linger.
png: $(OUTPUTS)
	rm -rf build/png && mkdir -p build/png
	$(TYPST) --ppi 72 $(DECK) 'build/png/slide-{0p}.png'

# All pages tiled into one image, for a whole-deck look.
sheet: png
	magick montage build/png/slide-*.png -tile 4x -geometry +6+6 -background '#888' build/sheet.png

check: $(OUTPUTS)

build/sim: examples/cli_parser.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -o $@ $<

build/cli_help.txt: build/sim
	{ echo '$$ ./sim --help'; build/sim --help; } > $@

build/cli_run.txt: build/sim
	{ echo '$$ ./sim --dt 0.5 --steps 20'; build/sim --dt 0.5 --steps 20; } > $@

check-mpi: examples/make_mpi_struct_type.cpp
	@mkdir -p build
	mpicxx $(CXXFLAGS) -o build/mpi_struct $<
	mpirun --oversubscribe -n 2 build/mpi_struct

watch: $(OUTPUTS)
	typst watch --root . $(DECK) build/slides.pdf

clean:
	rm -rf build
