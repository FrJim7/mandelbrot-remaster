#ifndef SAVE_IMAGE_CUDA_HPP_
#define SAVE_IMAGE_CUDA_HPP_

#include "vector"
#include "config.hpp"
#include "math/window.hpp"

namespace mandel {

    struct CudaBGR {
        unsigned char b = 0;
        unsigned char g = 0;
        unsigned char r = 0;
        unsigned char a = 255;
    };
    
    void ImageGetColors(const Window& source, std::vector<int> &colors, 
	std::vector<CudaBGR>& h_bgr, const MandelbrotConfig& config);

} // namespace mandel

#endif // SAVE_IMAGE_CUDA_HPP_
