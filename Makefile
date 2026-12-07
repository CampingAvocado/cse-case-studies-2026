# Run inside `nix develop`.
CXX      ?= g++
CXXFLAGS := -std=c++26 -freflection -Wall -Wextra
TYPST    := typst compile --root .
DECK     := slides/slides.typ
OUTPUTS  := build/cli_help.txt build/cli_run.txt build/before_help.txt

.PHONY: pdf png sheet check watch clean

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
	{ echo '$$ ./sim --help'; cd build && ./sim --help; } | cat -s | sed '1{n;/^$$/d}' > $@

build/cli_run.txt: build/sim
	{ echo '$$ ./sim --dt 0.5 --steps 20'; cd build && ./sim --dt 0.5 --steps 20; } > $@

build/before/sim: examples/cli11_before.cpp
	@mkdir -p build/before
	$(CXX) $(CXXFLAGS) -o $@ $<

build/before_help.txt: build/before/sim
	{ echo '$$ ./sim --help'; cd build/before && ./sim --help; } | cat -s | sed '1{n;/^$$/d}' > $@

watch: $(OUTPUTS)
	typst watch --root . $(DECK) build/slides.pdf

clean:
	rm -rf build
