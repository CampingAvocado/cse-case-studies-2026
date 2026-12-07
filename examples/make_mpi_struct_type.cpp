#include <meta>
#include <array>
#include <cstdio>
#include <mpi.h>

// Not consteval: with OpenMPI, MPI_DOUBLE etc. are not constant expressions.
template <typename T> MPI_Datatype mpi_type();
template <> MPI_Datatype mpi_type<double>() { return MPI_DOUBLE; }
template <> MPI_Datatype mpi_type<int>()    { return MPI_INT; }

// [slide:particle]
struct Particle {
    double x, y, z;
    int id;
};
// [end]

// [slide:make_type]
template <typename T>
MPI_Datatype make_mpi_struct_type() {
    static constexpr auto members = std::define_static_array(
        std::meta::nonstatic_data_members_of(^^T, std::meta::access_context::current()));
    constexpr std::size_t N = members.size();

    std::array<int, N>          lengths{};
    std::array<MPI_Aint, N>     offsets{};
    std::array<MPI_Datatype, N> types{};

    std::size_t i = 0;
    template for (constexpr auto m : members) {
        lengths[i] = 1;
        offsets[i] = static_cast<MPI_Aint>(std::meta::offset_of(m).bytes);
        types[i]   = mpi_type<typename [:std::meta::type_of(m):]>(); // splice type
        ++i;
    }

    MPI_Datatype dt;
    MPI_Type_create_struct(N, lengths.data(), offsets.data(), types.data(), &dt);
    MPI_Type_commit(&dt);
    return dt;
}
// [end]

int main(int argc, char** argv) {
    MPI_Init(&argc, &argv);
    int rank;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Datatype dt = make_mpi_struct_type<Particle>();

    Particle p{};
    if (rank == 0) {
        p = {1.0, 2.0, 3.0, 42};
        MPI_Send(&p, 1, dt, 1, 0, MPI_COMM_WORLD);
    } else if (rank == 1) {
        MPI_Recv(&p, 1, dt, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        std::printf("rank 1 received: x=%g y=%g z=%g id=%d\n", p.x, p.y, p.z, p.id);
    }
    MPI_Type_free(&dt);
    MPI_Finalize();
}
