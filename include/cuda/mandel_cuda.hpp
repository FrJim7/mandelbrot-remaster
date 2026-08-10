#ifndef MANDEL_CUDA_HPP_
#define MANDEL_CUDA_HPP_

#include <vector>

#include "config.hpp"
#include "math/window.hpp"

namespace mandel {
    enum class FractalType {
        kSimpleMandelbrot = 0,
        kTripleMandelbrot
    };

    void Fractal(
        const Window& source, const Window& fractal, 
        const MandelbrotConfig& config, FractalType f);
}

#endif // MANDEL_CUDA_HPP_