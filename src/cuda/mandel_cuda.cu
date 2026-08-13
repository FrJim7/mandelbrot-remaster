#include "cuda/mandel_cuda.hpp"

#include <cstdio>
#include <vector>
#include <cuda_runtime.h>

#include "save_image.hpp"
#include "math/window.hpp"
#include "math/complex.hpp"
#include "cuda/cuda_attributes.hpp"

namespace mandel {

CUDA_DEVICE Complex Scale(Window source, Window fractal, Complex coordinates) {
    return Complex(fractal.left() + coordinates.real() / source.Width() * fractal.Width(),
        fractal.top() + coordinates.imag() / source.Height() * fractal.Height());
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
CUDA_GLOBAL void GetNumberIterations(
    Window source, Window fractal, int max_iter,
    int* colors, F function) {
    int x = threadIdx.x + blockDim.x * blockIdx.x;
	int y = threadIdx.y + blockDim.y * blockIdx.y;

    if (x < source.Width() && y < source.Height()) {
        Complex coor((double)x, (double)y);
        coor = Scale(source, fractal, coor);

        int z = y * source.Width() + x;
        colors[z] = Escape(max_iter, coor, function);
    }
}

template <typename F>
CUDA_GLOBAL void GetNumberIterationsUnbound(
    Window source, Window fractal, int max_iter,
    int* colors, F function) {
    int x = threadIdx.x + blockDim.x * blockIdx.x;
	int y = threadIdx.y + blockDim.y * blockIdx.y;

    Complex coor((double)x, (double)y);
    coor = Scale(source, fractal, coor);

    int z = y * source.Width() + x;
    colors[z] = Escape(max_iter, coor, function);
}

// Use the unchecked kernel when the grid exactly covers the source.
// Otherwise, use the bounds-checked kernel for arbitrary dimensions.
void Fractal(
    const Window& source, const Window& fractal, const MandelbrotConfig& config, FractalType f) {
    int* d_colors;
    std::vector<int> colors(static_cast<int>(source.Size()));
    const int thread_count_x = 16;
    const int thread_count_y = 16;
    const int dblock_count_x = static_cast<int>(std::ceil(source.Width() / thread_count_x));
    const int dblock_count_y = static_cast<int>(std::ceil(source.Height() / thread_count_y));

    dim3 threads(thread_count_x, thread_count_y);
    dim3 dblocks(dblock_count_x, dblock_count_y);

    if(cudaMalloc(&d_colors, sizeof(int) * colors.size()) != cudaError::cudaSuccess) {
        printf("Error generating device memory for color array");
        return;
    }

    switch (f)
    {
    case FractalType::kSimpleMandelbrot: {
        auto function = [] CUDA_HOST_DEVICE (Complex z, Complex c) -> Complex { 
            return z * z + c; 
        };

        if ((static_cast<int>(source.Width()) % thread_count_x) == 0 &&
            (static_cast<int>(source.Height()) % thread_count_y) == 0) {
            GetNumberIterationsUnbound<<<dblocks, threads>>>(
                source, fractal, config.maximum_iteration, d_colors, function);
        } else {
            GetNumberIterations<<<dblocks, threads>>>(
                source, fractal, config.maximum_iteration, d_colors, function);  
        }
        cudaError_t error = cudaGetLastError();
if (error != cudaSuccess) {
    printf("Kernel launch error: %s\n", cudaGetErrorString(error));
    return;
}

        break;
    }
    case FractalType::kTripleMandelbrot: {
        auto function = [] CUDA_HOST_DEVICE (Complex z, Complex c) -> Complex { 
            return z * z * z + c; 
        };
        if ((static_cast<int>(source.Width()) % thread_count_x) == 0 &&
            (static_cast<int>(source.Height()) % thread_count_y) == 0) {
            GetNumberIterationsUnbound<<<dblocks, threads>>>(
                source, fractal, config.maximum_iteration, d_colors, function);
        } else {
            GetNumberIterations<<<dblocks, threads>>>(
                source, fractal, config.maximum_iteration, d_colors, function);
        }
        break;
        cudaError_t error = cudaGetLastError();
if (error != cudaSuccess) {
    printf("Kernel launch error: %s\n", cudaGetErrorString(error));
    return;
}
    }
    default:
        return;
    }

    if(cudaDeviceSynchronize() != cudaError::cudaSuccess) {
        printf("Error in kernel sincronization");
        cudaFree(d_colors);
        return;
    }

    if(cudaMemcpy(
        colors.data(), d_colors, 
        sizeof(int) * colors.size(),cudaMemcpyKind::cudaMemcpyDeviceToHost) !=
        cudaError::cudaSuccess) {
        printf("Error in host copy");
    }

    printf("%d %d %d %d %d\n",
       colors[0],
       colors[1],
       colors[2],
       colors[3],
       colors[4]);

    cudaFree(d_colors);

    plot(source, colors, config);
}

} // namespace mandel