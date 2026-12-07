// Best practice before C++26: a parsing library (CLI11) bound to a config struct.
#include <CLI/CLI.hpp>
#include <iostream>
#include <string>

// [slide:before]
struct SimConfig {
    double dt = 0.01;
    int steps = 1000;
    std::string out = "result.h5";
};

void add_options(CLI::App& app, SimConfig& cfg) {
    app.add_option("--dt", cfg.dt, "Time step size");
    app.add_option("--steps", cfg.steps, "Total iterations");
    app.add_option("--out", cfg.out, "Output file");
}
// [end]

int main(int argc, char** argv) {
    CLI::App app;
    SimConfig cfg;
    add_options(app, cfg);
    CLI11_PARSE(app, argc, argv);
    std::cout << "dt=" << cfg.dt << " steps=" << cfg.steps << " out=" << cfg.out << "\n";
}
