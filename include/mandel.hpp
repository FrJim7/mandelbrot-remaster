#ifndef MANDEL_HPP_
#define MANDEL_HPP_

#include "config.hpp"

namespace mandel {

void CreateSimpleMandelbrot(const MandelbrotConfig& config);
void CreateTripleMandelbrot(const MandelbrotConfig& config);

}  // namespace mandel

#endif  // MANDEL_HPP_