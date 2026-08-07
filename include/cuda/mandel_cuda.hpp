#ifndef MANDEL_CUDA_HPP_
#define MANDEL_CUDA_HPP_

#include <vector>

#include "config.hpp"
#include "math/window.hpp"

namespace mandel {
    template <typename F>
    void Fractal(
        Window &source, Window &fractal, const MandelbrotConfig& config,
        std::vector<int> &colors, F function);
}

#endif // MANDEL_CUDA_HPP_