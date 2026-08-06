#ifndef COMPLEX_HPP_
#define COMPLEX_HPP_

#include <cmath>

#include "cuda/cuda_attributes.hpp"

namespace mandel {

class Complex {
public:
    //Constructors
    CUDA_HOST_DEVICE Complex() = default;
    CUDA_HOST_DEVICE Complex(double value) 
        : real_(value), imag_(value) 
        {} 
    CUDA_HOST_DEVICE Complex(double real, double imag) 
        : real_(real), imag_(imag)
        {}

    //Utilities
    /*
    This implementation targets CUDA 13.3, where std::pow and std::sqrt are s
    upported in host and device code. Portability to older CUDA toolkits 
    should be verified before assuming the same behavior.
    */
    CUDA_HOST_DEVICE double Abs() {
        return std::sqrt(std::pow(real_, 2) + std::pow(imag_, 2));
    }

    //Operators
    CUDA_HOST_DEVICE Complex& operator= (const Complex& other) {
        this->real_ = other.real_;
        this->imag_ = other.imag_;
        return *this;
    }

    CUDA_HOST_DEVICE Complex operator+ (const Complex& other) const{
        return Complex(real_ + other.real_, imag_ + other.imag_);
    }

    CUDA_HOST_DEVICE Complex operator- (const Complex& other) const{
        return Complex(real_ - other.real_, imag_ - other.imag_);
    }

    CUDA_HOST_DEVICE Complex operator* (const Complex& other) const{
        return Complex((real_ * other.real_) - (imag_ * other.imag_), 
            (real_ * other.imag_) + (imag_ * other.real_));
    }

    CUDA_HOST_DEVICE Complex operator/ (const Complex& other) const{
        Complex denominator = (*this) * Complex(other.real_, -(other.imag_));
        double conjugator = (other * Complex(other.real_, -(other.imag_))).real_;

        return Complex(denominator.real_ / conjugator,
            denominator.imag_ / conjugator);
    }

    CUDA_HOST_DEVICE Complex operator* (const double& other) const{
        return Complex(real_ * other, imag_ * other);
    }

    CUDA_HOST_DEVICE Complex operator/ (const double& other) const{
        return Complex(real_ / other, imag_ / other);
    }

    //Getters and Setters
    void set_real(double real) {
        real_ = real;
    }
    CUDA_HOST_DEVICE double real() const {
        return real_;
    }

    void set_imag(double imag) {
        imag_ = imag;
    }
    CUDA_HOST_DEVICE double imag() const {
        return imag_;
    }
private:
    double real_ = 0.0;
    double imag_ = 0.0;
};

}

#endif // COMPLEX_HPP