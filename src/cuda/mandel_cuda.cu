#include "cuda/mandel_cuda.hpp"

#include <cstdio>
#include <vector>
#include <cuda_runtime.h>

#include "math/window.hpp"
#include "math/complex.hpp"
#include "cuda/cuda_attributes.hpp"

namespace mandel {

CUDA_DEVICE Complex Scale(Window source, Window fractal, Complex coordinates) {
    return Complex(coordinates.real() / (source.Width() * fractal.Width() + fractal.left()),
        coordinates.imag() / (source.Height() * fractal.Height() + fractal.top()));
}

template <typename F>
CUDA_DEVICE int Escape(int max_iter, Complex coordinates, F function) {
    Complex z(0);
    int iter = 0;

    while(z.Abs() < 2.0 && iter < max_iter) {
        z = function(z, coordinates);
        iter++;
    }

    return iter;
}

template <typename F>
CUDA_HOST_DEVICE void GetNumberIterations(
    Window source, Window fractal, int max_iter,
    int* colors, F function) {
    int x = threadIdx.x + blockDim.x * blockIdx.x;
	int y = threadIdx.y + blockDim.y * blockIdx.y;

    if (x < source.Width() && y < source.Height()) {
        Complex coor((double)x, (double)y);
        coor = scale(source, fractal, coor);

        int z = y * source.Width() + x;
        colors[z] = Escape(max_iter, coor, function);
    }
}

template <typename F>
void Fractal(
    Window &source, Window &fractal, const MandelbrotConfig& config, 
    std::vector<int> &colors, F function) {
    const int thread_count_x = 16;
    const int thread_count_y = 16;
    const int dblock_count_x = source.Width() / thread_count_x;
    const int dblock_count_y = source.Height() / thread_count_y;
    dim3 threads(thread_count_x, thread_count_x);
    dim3 dblocks(dblock_count_x, dblock_count_y);

    int* d_colors;
    if(cudaMalloc(&d_colors, sizeof(int) * colors.size()) != cudaSuccess) {
        printf("Error generating device memory for color array");
        return;
    }

    GetNumberIterations<<<dblocks, threads>>>(
        source, fractal, config.maximum_iteration, d_colors, function);
    cudaDeviceSynchronize();

    cudaMemcpy(colors.data(), d_colors, sizeof(int) * colors.size(),cudaMemcpyKind::cudaMemcpyDeviceToHost);
    cudaFree(d_colors);
}

} // namespace mandel