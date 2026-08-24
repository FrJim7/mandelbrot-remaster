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
    const int width = static_cast<int>(source.Width());
    const int height = static_cast<int>(source.Height());

    if (x >= width || y >= height) {
      return;
    }

    Complex coor(x, y);
    coor = Scale(source, fractal, coor);

    int k = y * width + x;
    colors[k] = Escape(max_iter, coor, function);
}

void Fractal(
    const Window& source, const Window& fractal, const MandelbrotConfig& config, FractalType f) {
    int* d_colors;
    std::vector<int> h_colors(static_cast<int>(source.Size()));

    cudaError_t error = cudaMalloc(&d_colors, sizeof(int) * h_colors.size());
    if (error != cudaSuccess) {
        printf("cudaMalloc error: %s\n", cudaGetErrorString(error));
        return;
    }
    
    const int thread_count_x = 16;
    const int thread_count_y = 16;
    const int dblock_count_x = 
        (static_cast<int>(source.Width()) + thread_count_x - 1) / thread_count_x;
    const int dblock_count_y = 
        (static_cast<int>(source.Height()) + thread_count_y - 1) / thread_count_y;

    dim3 threads(thread_count_x, thread_count_y);
    dim3 dblocks(dblock_count_x, dblock_count_y);

    auto simple_mandelbrot_function = [] CUDA_HOST_DEVICE (Complex z, Complex c) -> Complex {
        return z * z + c;
    };

    auto triple_mandelbrot_function = [] CUDA_HOST_DEVICE (Complex z, Complex c) -> Complex {
        return z * z * z + c;
    };
    
    switch (f)
    {
    case FractalType::kSimpleMandelbrot: {
         GetNumberIterations<<<dblocks, threads>>>(
            source, fractal, config.maximum_iteration, d_colors, 
            simple_mandelbrot_function);
        break;
    }
    case FractalType::kTripleMandelbrot: {
         GetNumberIterations<<<dblocks, threads>>>(
            source, fractal, config.maximum_iteration, d_colors, 
            triple_mandelbrot_function);
        break;
    }
    default:
        return;
    }   
    error = cudaGetLastError();
    if (error != cudaSuccess) {
        printf("GetNumberIterations error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        return;
    }

    error = cudaDeviceSynchronize();
    if (error != cudaSuccess) {
        printf("cudaDeviceSynchronize error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        return;
    }

    error = cudaMemcpy(
        h_colors.data(), d_colors, 
        sizeof(int) * h_colors.size(), cudaMemcpyKind::cudaMemcpyDeviceToHost);
    if (error != cudaSuccess) {
        printf("cudaMemcpy error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        return;
    }

    error = cudaFree(d_colors);
    if (error != cudaSuccess) {
        printf("cudaFree error: %s\n", cudaGetErrorString(error));
    }

    plot(source, h_colors, config);
}

} // namespace mandel