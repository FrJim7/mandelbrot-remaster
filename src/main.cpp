#include "mandel.hpp"

int main(int argc, char* argv[]) {
    mandel::MandelbrotConfig simple_mandelbrot;
    mandel::MandelbrotConfig triple_mandelbrot(500, true, "triple_mandelbrot.png");

    mandel::CreateSimpleMandelbrot(simple_mandelbrot);
    mandel::CreateTripleMandelbrot(triple_mandelbrot);

    return 0;
}