#ifndef SAVE_IMAGE_H_
#define SAVE_IMAGE_H_

#include <vector>
#include "config.hpp"
#include "math/window.hpp"

void plot(const mandel::Window &scr, std::vector<int> &color, const mandel::MandelbrotConfig& config);

#endif  // SAVE_IMAGE_H_