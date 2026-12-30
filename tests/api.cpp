#include <pi_blas.hpp>
#include <cstdio>
#include <vector>

template<class T, class Gemm>
bool check_gemm(Gemm gemm) {
    T a[] = {1, 2, 3, 4, 5, 6};
    T b[] = {1, 2, 3, 4, 5, 6};
    T c[] = {2, 4, 6, 8};
    return gemm(a, b, c, 2, 0.5, 2, 3, 2) == piSuccess &&
           c[0] == 45 && c[1] == 58 && c[2] == 101 && c[3] == 132;
}

int main() {
    if (!check_gemm<float>(piGemmFp32) || !check_gemm<double>(piGemmFp64)) {
        std::fprintf(stderr, "GEMM failed\n");
        return 1;
    }
    // All work in the final row exercises empty worker partitions.
    int rows[] = {0, 0, 0, 0, 1024};
    std::vector<int> columns(1024);
    for (int i = 0; i < 1024; ++i) columns[i] = i;
    std::vector<double> values(1024, 2), x(1024, 3);
    double y[] = {-1, -1, -1, -1};
    pi_csr a{4, 1024, 1024, rows, columns.data(), values.data()};
    if (piSpMV(&a, x.data(), y) != piSuccess ||
        y[0] != 0 || y[1] != 0 || y[2] != 0 || y[3] != 6144) {
        std::fprintf(stderr, "CSR SpMV failed\n");
        return 1;
    }
}
