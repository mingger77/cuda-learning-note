#include <cuda_runtime.h>
#include <stdio.h>

#define CUDA_CHECK(expr_to_check) do {                      \
    cudaError_t err = expr_to_check;                        \
    if (err != cudaSuccess) {                               \
        fprintf(stderr,                                     \
                "CUDA Runtime Error: %s:%i:%d = %s\n",      \
                __FILE__,                                   \
                __LINE__,                                   \
                err,                                        \
                cudaGetErrorString(err));                   \
    }                                                       \
} while(0)

int main()
{
    float* ptr = nullptr;

    CUDA_CHECK(cudaMalloc(&ptr, 1024 * sizeof(float)));

    printf("Allocate sucessfully\n");

    CUDA_CHECK(cudaFree(ptr));

    return 0;
}