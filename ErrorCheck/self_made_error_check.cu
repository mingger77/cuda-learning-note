#include <cuda_runtime.h>
#include <stdio.h>

int main()
{
    float* ptr = nullptr;

    // Error 1: allocate a huge memory.
    cudaError_t error_1 = cudaMalloc(&ptr, (size_t) - 1);

    if (error_1 != cudaSuccess) {
        printf("error password: %d\n", error_1);
        printf("error description: %s\n", cudaGetErrorString(error_1));

    } else {
        printf("Success\n");
        cudaFree(ptr);
    }

    // Error 2: pass data to an empty pointer.
    cudaError_t error_2 = cudaMemcpy(nullptr, nullptr, 1024, cudaMemcpyHostToDevice);
    
    if (error_2 != cudaSuccess) {
        printf("error password: %d\n", error_2);
        printf("error description: %s\n", cudaGetErrorString(error_2));

    } else {
        printf("Success\n");
    }

    return 0;
}