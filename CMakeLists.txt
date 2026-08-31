cmake_minimum_required(VERSION 3.25)

project(fractalviewer
	LANGUAGES CXX CUDA
)

set(FREEIMAGE_DIR "${CMAKE_SOURCE_DIR}/deps/FreeImage")

add_library(FreeImage SHARED IMPORTED)

set_target_properties(FreeImage PROPERTIES
    IMPORTED_IMPLIB "${FREEIMAGE_DIR}/lib/FreeImage.lib"
    IMPORTED_LOCATION "${FREEIMAGE_DIR}/lib/FreeImage.dll"
    INTERFACE_INCLUDE_DIRECTORIES "${FREEIMAGE_DIR}/include"
)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/bin/$<CONFIG>")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_ARCHITECTURES 75)

add_executable(mandel
	src/main.cpp
	src/mandel.cpp
	src/save_image.cpp
	src/cuda/mandel_cuda.cu
	src/cuda/save_image_cuda.cu
)

target_include_directories(mandel
    PRIVATE
        include
)

target_compile_options(mandel
    PRIVATE
        $<$<COMPILE_LANGUAGE:CUDA>:--extended-lambda>
)

target_link_libraries(mandel
    PRIVATE
	 FreeImage
)

add_custom_command(TARGET mandel POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "$<TARGET_FILE:FreeImage>"
        "$<TARGET_FILE_DIR:mandel>/FreeImage.dll"
)