# Mandelbrot Remaster

A modern CUDA implementation of the Mandelbrot set built as a personal portfolio project.

The objective of this project is not only to generate Mandelbrot images, but also to explore GPU programming, software architecture, and performance optimization using modern C++17 and CUDA.

The project is intentionally developed in multiple stages. The first implementation focuses on writing the algorithm using **raw CUDA** with minimal abstractions. Later versions will introduce higher-level CUDA libraries such as **Thrust** and **CUB** to compare implementation complexity, readability, and performance.

---

## Objectives

* Learn low-level CUDA programming.
* Design a clean and maintainable C++ project.
* Compare raw CUDA against CUDA libraries.
* Produce high-quality Mandelbrot images.
* Measure and optimize GPU performance.

---

## Planned Features

### Version 1 — Raw CUDA

* Custom complex number implementation
* Raw CUDA kernels
* Mandelbrot iteration
* Image generation
* Basic coloring
* Manual memory management

### Version 2 — CUDA Libraries

* Thrust implementation
* CUB optimizations
* Performance comparison
* Cleaner high-level implementation

### Future Improvements

* Zoom animations
* Multiple coloring algorithms
* Smooth coloring
* Distance estimation
* Performance benchmarks
* CMake build system

---

## Project Structure

```text
.
├── bin/            # Generated executables
├── build/          # Object files
├── data/           # Generated images
├── include/        # Public headers
│   └── cuda/
├── lib/            # Third-party libraries
├── src/
│   └── cuda/
├── build.bat
└── README.md
```

---

## Requirements

* CUDA Toolkit 13+
* Visual Studio Build Tools
* NVIDIA GPU
* C++17

## Compatibility

This project targets CUDA 13.3.

The current implementation assumes the availability of the CUDA math
functions provided by this toolkit. Supporting older CUDA versions would
primarily require conditional compilation using CUDA version macros and
alternative implementations where necessary.

---

## Build

Run

```text
build.bat
```

The executable will be generated inside:

```text
bin/
```

## License

This project is released under the MIT License.
