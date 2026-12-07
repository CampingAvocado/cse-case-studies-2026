#include <meta>
#include <iostream>
#include <sstream>
#include <string_view>

// [slide:config]
struct Help {
    const char* text;
    consteval Help(const char* s) : text(std::define_static_string(std::string_view(s))) {}
};

struct SimConfig {
    [[=Help{"Time step size"}]]      double dt = 0.01;
    [[=Help{"Total iterations"}]]    int steps = 1000;
    [[=Help{"Output VTK file"}]]     bool write_vtk = false;
};
// [end]

// [slide:parse]
template <typename T>
T parse_args(int argc, char** argv) {
    T cfg{};
    static constexpr auto members = std::define_static_array(
        std::meta::nonstatic_data_members_of(^^T, std::meta::access_context::current()));

    for (int i = 1; i < argc; ++i) {
        std::string_view arg = argv[i];
        template for (constexpr auto m : members) {
            if (arg == "--help") {
                constexpr auto anns = std::define_static_array(
                    std::meta::annotations_of_with_type(m, ^^Help));
                std::cout << "--" << std::meta::identifier_of(m) << " : "
                          << std::meta::extract<Help>(anns[0]).text << "\n";
            } else if (arg.starts_with("--") && arg.substr(2) == std::meta::identifier_of(m)) {
                std::istringstream(argv[++i]) >> cfg.[:m:]; // splice member
            }
        }
    }
    return cfg;
}
// [end]

int main(int argc, char** argv) {
    auto cfg = parse_args<SimConfig>(argc, argv);
    std::cout << "dt=" << cfg.dt << " steps=" << cfg.steps
              << " write_vtk=" << cfg.write_vtk << "\n";
}
