#ifndef MANDELBROT_CONFIG_HPP_
#define MANDELBROT_CONFIG_HPP_

#include <string>

namespace mandel {

struct MandelbrotConfig {
    MandelbrotConfig() = default;

    explicit MandelbrotConfig(int max_iteration,
                     bool use_smooth_colors,
                     std::string output_file)
        : maximum_iteration(max_iteration), 
          smooth_colors(use_smooth_colors),
          mandelbrot_file_name(std::move(mandelbrot_file_name)) {}

    
    int maximum_iteration = 500;
    bool smooth_colors = true;
    std::string mandelbrot_file_name = "mandelbrot.png";
};

} // namespace mandel

#endif // MANDELBROT_CONFIG_HPP_