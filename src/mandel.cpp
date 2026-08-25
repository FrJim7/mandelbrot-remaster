#include "mandel.hpp"

#include "config.hpp"
#include "math/window.hpp"
#include "math/complex.hpp"
#include "cuda/mandel_cuda.hpp"
#include "cuda/cuda_attributes.hpp"

namespace mandel {

void CreateSimpleMandelbrot(const MandelbrotConfig& config) {
    Window image_viewport = Window(0.0, 4096.0, 0.0, 4096.0);
    Window fractal_domain = Window(-2.2, 1.2, -1.7, 1.7);

    Fractal(image_viewport, fractal_domain, config, FractalType::kSimpleMandelbrot);
}

void CreateTripleMandelbrot(const MandelbrotConfig& config) {
    Window image_viewport = Window(0.0, 4096.0, 0.0, 4096.0);
    Window fractal_domain = Window(-1.5, 1.5, -1.5, 1.5);

    Fractal(image_viewport, fractal_domain, config, FractalType::kTripleMandelbrot);
}

}  // namespace mandel
