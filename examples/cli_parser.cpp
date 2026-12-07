// C++26: the CLI11 options are generated from the struct by reflection.
#include <meta>
#include <CLI/CLI.hpp>
#include <iostream>
#include <string>

// [slide:config]
struct Help {
    const char* text;
    // annotations can't hold a pointer to a string literal
    consteval Help(const char* s)
        : text(std::define_static_string(std::string_view(s))) {}
};

struct SimConfig {
    [[=Help{"Time step size"}]]   double dt = 0.01;
    [[=Help{"Total iterations"}]] int steps = 1000;
    [[=Help{"Output file"}]]      std::string out = "result.h5";
};
// [end]

// [slide:parse]
template <typename T>
void add_options(CLI::App& app, T& cfg) {
    namespace meta = std::meta;
    constexpr auto ctx = meta::access_context::current();
    template for (constexpr auto m : std::define_static_array(
            meta::nonstatic_data_members_of(^^T, ctx))) {
        constexpr auto anns = std::define_static_array(
            meta::annotations_of_with_type(m, ^^Help));
        static_assert(anns.size() == 1, "every option needs Help");
        constexpr auto help = meta::extract<Help>(anns[0]);
        auto name = "--" + std::string(meta::identifier_of(m));
        app.add_option(name, cfg.[:m:], help.text);
    }
}
// [end]

void run_simulation(const SimConfig& cfg) {
    std::cout << "running: dt=" << cfg.dt << " steps=" << cfg.steps
              << " out=" << cfg.out << "\n";
}

// [slide:main]
int main(int argc, char** argv) {
    CLI::App app;
    SimConfig cfg;
    add_options(app, cfg);
    CLI11_PARSE(app, argc, argv);
    run_simulation(cfg);
}
// [end]
