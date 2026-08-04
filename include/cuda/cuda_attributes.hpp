#ifndef CUDA_ATTRIBUTES_HPP_
#define CUDA_ATTRIBUTES_HPP_

#ifdef __CUDACC__

#include <cuda_runtime.h>

#define CUDA_DEVICE __device__
#define CUDA_HOST_DEVICE __host__ __device__

#else

#define CUDA_DEVICE
#define CUDA_HOST_DEVICE 

#endif // __CUDACC__

#endif // CUDA_ATTRIBUTES_HPP_