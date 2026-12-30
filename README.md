# PiperRT

PiperRT is a C++17 library for row-major matrix multiplication and sparse
matrix-vector products on Linux. The CPU library uses pthreads. CUDA kernels
are available separately for in-tree experiments.

## Build and test

With CMake 3.20+, a C++17 compiler and pthreads, run

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j 4
ctest --test-dir build --output-on-failure
./build/bin/pi_info
```

The default tests use synthetic inputs and run with one and four threads.
Set `PI_THREAD_NUM` before the first operation to change the default of one.

## Use in another project

```sh
cmake --install build --prefix "$PWD/build/stage"
cmake -S examples/consumer -B build/client -DCMAKE_PREFIX_PATH="$PWD/build/stage"
cmake --build build/client
./build/client/example
```

The [example](examples/consumer/main.cpp) computes a dot product and prints
`11`. In your CMake project, link the exported target to get headers and pthreads.

```cmake
find_package(PiperRT CONFIG REQUIRED)
target_link_libraries(my_program PRIVATE piper-rt::blas)
```

| Entry point | Contract |
| --- | --- |
| `piGemmFp32`, `piGemmFp64` | For positive dimensions, compute C = αAB + βC with contiguous A (m × k), B (k × n), C (m × n). Pass dimensions in m, k, n order. |
| `piSpMV` | Multiply a zero-based double CSR matrix by x and overwrite y. Supply valid row offsets and column indices. |
| `csr_create`, `csr_destroy` | Allocate and release CSR storage. Only destroy storage owned by the library. |

See [pi_blas.hpp](include/pi_blas.hpp) and [pi_csr.hpp](include/pi_csr.hpp)
for signatures. Check the returned status against `piSuccess`.

## Optional builds

- Eigen3 enables the standalone `test_spmv_cpu` comparison with external data.
- `-DPIPER_ENABLE_CPU_BLAS=ON` looks for OpenBLAS for `test_cpu_gemm`.
  Add `-DPIPER_ENABLE_MKL=ON` to allow MKL as a fallback.
- `-DPIPER_ENABLE_CUDA=ON` builds the CUDA target and device diagnostics
  with the CUDA Toolkit. Set `CMAKE_CUDA_ARCHITECTURES` for your GPU.
  Only the CPU API is installed.

Read the [contributor guide](CONTRIBUTING.md) for module boundaries and checks.
