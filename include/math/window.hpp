#ifndef WINDOW_HPP_
#define WINDOW_HPP_

#include "cuda/cuda_attributes.hpp"

namespace mandel {

class Window {
public:
    Window() = default;
    Window(double left, double right, double top, double bottom) 
        : left_(left), right_(right), top_(top), bottom_(bottom)
        {}

    CUDA_HOST_DEVICE double Size() const {
        return (Width() * Height());
    }

    CUDA_HOST_DEVICE double Width() const{
        return (right_ - left_);
    }

    CUDA_HOST_DEVICE double Height() const{
        return (bottom_ - top_);
    }

    CUDA_HOST_DEVICE double left() const {
        return left_;
    }

    double right() const {
        return right_;
    }

    CUDA_HOST_DEVICE double top() const {
        return top_;
    }

    double bottom() const {
        return bottom_;
    }

    void ResetWindow(double left, double right, double top, double bottom) {
        left_ = left;
        right_ = right;
        top_ = top;
        bottom_ = bottom;
    }

private:
    double left_ = 0.0;
    double right_ = 0.0;
    double top_ = 0.0;
    double bottom_ = 0.0;
};

} // namespace mandel

#endif // WINDOW_HPP_