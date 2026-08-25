#include "save_image.hpp"

#include <cstring>
#include <iostream>
#include <type_traits>
#include <FreeImage.h>

#include "config.hpp"
#include "math/window.hpp"
#include "cuda/save_image_cuda.hpp"

void plot(const mandel::Window &source, std::vector<int> &colors, const mandel::MandelbrotConfig& config) {
	// active only for static linking
	#ifdef FREEIMAGE_LIB
		FreeImage_Initialise();
	#endif

	static_assert(sizeof(RGBQUAD) == sizeof(mandel::CudaBGR),  
		"Structures must have the same size");
	static_assert(std::is_trivially_copyable_v<mandel::CudaBGR>,
		"Structures are not copiable");

	unsigned int width = static_cast<unsigned int>(source.Width()); 
	unsigned int height = static_cast<unsigned int>(source.Height());
	FIBITMAP *bitmap = FreeImage_Allocate(width, height, 32); // RGBA

	std::vector<mandel::CudaBGR> h_bgr(static_cast<int>(source.Size()));
	ImageGetColors(source, colors, h_bgr, config);

	std::memcpy(FreeImage_GetBits(bitmap), h_bgr.data(), 
		h_bgr.size() * sizeof(mandel::CudaBGR));

	// Save the image in a PNG file
	if (!FreeImage_Save(FIF_PNG, bitmap, config.mandelbrot_file_name.data(), PNG_DEFAULT)) {
	 std::cerr << "ERROR: FreeImage_Save failed\n";
	}

	// Clean bitmap;
	FreeImage_Unload(bitmap);

	// active only for static linking
	#ifdef FREEIMAGE_LIB
		FreeImage_DeInitialise();
	#endif
}
