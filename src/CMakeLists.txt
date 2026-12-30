add_library(piper_rt_core STATIC core/common.cpp core/pi_config.cpp core/pi_csr.cpp)
add_library(piper-rt::core ALIAS piper_rt_core)
set_target_properties(piper_rt_core PROPERTIES EXPORT_NAME core)
target_compile_features(piper_rt_core PUBLIC cxx_std_17)
target_include_directories(piper_rt_core
  PUBLIC "$<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>" "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
  PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(piper_rt_core PUBLIC Threads::Threads)

add_library(piper_rt_blas STATIC blas/pi_gemm.cpp blas/pi_spmv.cpp)
add_library(piper-rt::blas ALIAS piper_rt_blas)
set_target_properties(piper_rt_blas PROPERTIES EXPORT_NAME blas)
target_include_directories(piper_rt_blas PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(piper_rt_blas PUBLIC piper-rt::core)

# Private headers and optional providers belong to in-tree tools only.
add_library(piper_internal INTERFACE)
target_include_directories(piper_internal INTERFACE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(piper_internal INTERFACE piper-rt::blas)
target_compile_definitions(piper_internal INTERFACE
  PIPER_HAVE_BLAS=$<BOOL:${PIPER_HAVE_BLAS}>
  PIPER_HAVE_MKL=$<BOOL:${PIPER_HAVE_MKL}>
  PIPER_HAVE_CUDA=$<BOOL:${PIPER_HAVE_CUDA}>)

if(PIPER_HAVE_CUDA)
  add_library(piper_rt_cuda STATIC cuda/axpy_kernels.cu cuda/gemm_kernel.cu
    cuda/spmv_kernels.cu cuda/cuda_common.cu)
  add_library(piper-rt::cuda ALIAS piper_rt_cuda)
  target_link_libraries(piper_rt_cuda PUBLIC piper_internal CUDA::cudart CUDA::cublas CUDA::cusparse)
  set_target_properties(piper_rt_cuda PROPERTIES CUDA_SEPARABLE_COMPILATION ON)
endif()
