#include <pi_blas.hpp>
#include <iostream>

int main() {
    float a[] = {1, 2}, b[] = {3, 4}, c[] = {0};
    if (piGemmFp32(a, b, c, 1, 0, 1, 2, 1) != piSuccess) return 1;
    std::cout << c[0] << '\n';
    return c[0] == 11 ? 0 : 1;
}
