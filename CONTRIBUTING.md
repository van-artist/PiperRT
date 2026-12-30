# Working on PiperRT

Keep installed declarations in `include/`. The target `piper-rt::core` owns
CSR storage and process configuration. `piper-rt::blas` depends on core and
implements the public operations. Keep CUDA dependencies in `src/cuda/`
and optional provider detection in `cmake/Providers.cmake`. The internal
target supplies private headers to tools and diagnostics.

Register new sources explicitly in the nearest CMakeLists.txt. Add a small
deterministic case to `tests/api.cpp` for numerical changes. Run both README
recipes from an empty build directory, including the installed consumer.
For a device change, include the toolkit version, GPU architecture and a
reproduction command. For performance claims, report dimensions, precision,
thread count, reference implementation and timing method.
