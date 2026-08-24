#include "cuda/save_image_cuda.hpp"

#include <vector>

#include "config.hpp"
#include "math/window.hpp"
#include "cuda/cuda_attributes.hpp"

namespace mandel {

CUDA_DEVICE CudaBGR GetBGRPrecisewiseLinear(int n, int iter_max) {
	int N = 256; // colors per element
	int N3 = N * N * N;
	// map n on the 0..1 interval (real numbers)
	double t = (double)n/(double)iter_max;
	// expand n on the 0 .. 256^3 interval (integers)
	n = (int)(t * (double) N3);

    CudaBGR color;
    color.b = n/(N * N);
	int nn = n - color.b * N * N;
	color.r = nn/N;
	color.g = nn - color.r * N;
    
	return color;
}

CUDA_DEVICE CudaBGR GetBGRSmooth(int n, int iter_max) {
	// map n on the 0..1 interval
	double t = (double)n/(double)iter_max;

    CudaBGR color;

	// Use smooth polynomials for r, g, b
	color.r = (int)(9*(1-t)*t*t*t*255);
	color.g = (int)(15*(1-t)*(1-t)*t*t*255);
	color.b =  (int)(8.5*(1-t)*(1-t)*(1-t)*t*255);	
	return color;
}

CUDA_GLOBAL void CalculateColors(Window source, 
	MandelbrotConfig config, int* colors, CudaBGR* d_bgr) {
	int x = threadIdx.x + blockDim.x * blockIdx.x;
	int y = threadIdx.y + blockDim.y * blockIdx.y;
    const int width = static_cast<int>(source.Width());
	const int height = static_cast<int>(source.Height());

	if (x >= width || y >= height) {
      return;
    }

	int k = y * width + x;

	if (config.smooth_colors) {
		d_bgr[k] = 
			GetBGRSmooth(colors[k], config.maximum_iteration);
	} else {
		d_bgr[k] = 
			GetBGRPrecisewiseLinear(colors[k], config.maximum_iteration);
	}
}

void ImageGetColors(const Window& source, std::vector<int> &colors, 
	std::vector<CudaBGR>& h_bgr, const MandelbrotConfig& config) {
	const int thread_count_x = 16;
    const int thread_count_y = 16;
    const int dblock_count_x = 
        (static_cast<int>(source.Width()) + thread_count_x - 1) / thread_count_x;
    const int dblock_count_y = 
        (static_cast<int>(source.Height()) + thread_count_y - 1) / thread_count_y;

    dim3 threads(thread_count_x, thread_count_y);
    dim3 dblocks(dblock_count_x, dblock_count_y);

	CudaBGR* d_bgr;
	cudaError_t error = cudaMalloc(&d_bgr, sizeof(CudaBGR) * static_cast<int>(source.Size()));
	if (error != cudaSuccess) {
        printf("cudaMalloc error in save_image_cuda.cu: %s\n", cudaGetErrorString(error));
        return;
    }
	
	int* d_colors;
	error = cudaMalloc(&d_colors, sizeof(int) * static_cast<int>(source.Size()));
	if (error != cudaSuccess) {
        printf("cudaMalloc error in save_image_cuda.cu: %s\n", cudaGetErrorString(error));
		cudaFree(d_bgr);
        return;
    }

	error = cudaMemcpy(
        d_colors, colors.data(), 
        sizeof(int) * colors.size(), cudaMemcpyKind::cudaMemcpyHostToDevice);
    if (error != cudaSuccess) {
        printf("cudaMemcpy error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
		cudaFree(d_bgr);
        return;
    }

	CalculateColors<<<dblocks, threads>>>(source, config, d_colors, d_bgr);
	error = cudaGetLastError();
    if (error != cudaSuccess) {
        printf("CalculateColors error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        cudaFree(d_bgr);
        return;
    }

	error = cudaDeviceSynchronize();
    if (error != cudaSuccess) {
        printf("cudaDeviceSynchronize in save_image_cuda.cu: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        cudaFree(d_bgr);
        return;
    }

	error = cudaMemcpy(
        h_bgr.data(), d_bgr, 
        sizeof(CudaBGR) * static_cast<int>(source.Size()), cudaMemcpyKind::cudaMemcpyDeviceToHost);
    if (error != cudaSuccess) {
        printf("cudaMemcpy error: %s\n", cudaGetErrorString(error));
        cudaFree(d_colors);
        cudaFree(d_bgr);
        return;
    }

	error = cudaFree(d_colors);
    if (error != cudaSuccess) {
        printf("cudaFree error: %s\n", cudaGetErrorString(error));
    }

	error = cudaFree(d_bgr);
    if (error != cudaSuccess) {
        printf("cudaFree error: %s\n", cudaGetErrorString(error));
    }
}

} // namespace mandel