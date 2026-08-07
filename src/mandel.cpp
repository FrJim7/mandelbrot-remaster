#include "mandel.hpp"

#include <chrono>
#include <functional>

#include "config.hpp"
#include "math/window.hpp"
#include "math/complex.hpp"

namespace mandel {

void CreateSimpleMandelbrot(const MandelbrotConfig& config) {
    Window image_viewport = Window(0.0, 4096.0, 0.0, 4096.0);
    Window fractal_domain = Window(-2.2, 1.2, -1.7, 1.7);

    

}

void CreateTripleMandelbrot(const MandelbrotConfig& config) {
    

}

}  // namespace mandel
