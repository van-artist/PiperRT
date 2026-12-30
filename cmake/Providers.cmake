set(PIPER_HAVE_MKL OFF)

set(MKL_ROOT "" CACHE PATH "Intel oneAPI MKL root")
if(PIPER_ENABLE_MKL)
  if(NOT MKL_ROOT AND DEFINED ENV{MKLROOT})
    set(MKL_ROOT "$ENV{MKLROOT}")
  endif()

  find_path(MKL_INCLUDE_DIR NAMES mkl.h HINTS "${MKL_ROOT}" PATH_SUFFIXES include)
  find_library(MKL_RT_LIB NAMES mkl_rt HINTS "${MKL_ROOT}" PATH_SUFFIXES lib lib/intel64 intel64 lib/x64)

  if(MKL_INCLUDE_DIR AND MKL_RT_LIB)
    set(PIPER_HAVE_MKL ON)
    set(MKL_LIBRARIES "${MKL_RT_LIB}")
    if(UNIX AND NOT APPLE)
      list(APPEND MKL_LIBRARIES pthread m dl)
    endif()
    add_library(Piper::MKL INTERFACE IMPORTED)
    target_include_directories(Piper::MKL INTERFACE "${MKL_INCLUDE_DIR}")
    target_link_libraries(Piper::MKL INTERFACE ${MKL_LIBRARIES})
  endif()
endif()

set(PIPER_HAVE_BLAS OFF)

set(PIPER_OPENBLAS_ROOT "" CACHE PATH "OpenBLAS root")


if(PIPER_ENABLE_CPU_BLAS)
  if(NOT PIPER_OPENBLAS_LIB)
    find_library(PIPER_OPENBLAS_LIB
      NAMES openblas openblas64_ openblas64
      HINTS "${PIPER_OPENBLAS_ROOT}" "$ENV{OpenBLAS_HOME}" "$ENV{OPENBLAS_ROOT}" "$ENV{CONDA_PREFIX}"
      PATH_SUFFIXES lib lib64
    )
  endif()

  if(PIPER_OPENBLAS_LIB)
    find_path(PIPER_CBLAS_INCLUDE_DIR
      NAMES cblas.h
      HINTS "${PIPER_OPENBLAS_ROOT}" "$ENV{OpenBLAS_HOME}" "$ENV{OPENBLAS_ROOT}" "$ENV{CONDA_PREFIX}"
      PATH_SUFFIXES include include/openblas
    )
    if(PIPER_CBLAS_INCLUDE_DIR)
      set(PIPER_HAVE_BLAS ON)
      add_library(Piper::CBLAS INTERFACE IMPORTED)
      target_include_directories(Piper::CBLAS INTERFACE "${PIPER_CBLAS_INCLUDE_DIR}")
      target_link_libraries(Piper::CBLAS INTERFACE "${PIPER_OPENBLAS_LIB}")
    endif()
  endif()
  if(NOT PIPER_HAVE_BLAS AND PIPER_HAVE_MKL)
    set(PIPER_HAVE_BLAS ON)
    add_library(Piper::CBLAS INTERFACE IMPORTED)
    target_include_directories(Piper::CBLAS INTERFACE "${MKL_INCLUDE_DIR}")
    target_compile_definitions(Piper::CBLAS INTERFACE PIPER_USE_MKL=1)
    target_link_libraries(Piper::CBLAS INTERFACE ${MKL_LIBRARIES})
  elseif(NOT PIPER_HAVE_BLAS AND PIPER_REQUIRE_CPU_BLAS)
    message(FATAL_ERROR "CPU CBLAS requested but no provider found")
  endif()
endif()

set(PIPER_HAVE_CUDA OFF)
if(PIPER_ENABLE_CUDA)
  enable_language(CUDA)
  set(CMAKE_CUDA_STANDARD 17)
  set(CMAKE_CUDA_STANDARD_REQUIRED ON)
  find_package(CUDAToolkit REQUIRED)
  set(PIPER_HAVE_CUDA ON)
endif()
