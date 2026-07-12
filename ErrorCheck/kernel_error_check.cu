#include <cuda_runtime.h>
#include <stdio.h>

__global__ void empty_kernel()
{
    // An empty kernel, do nothing
}

int main()
{
    // Set an invaild enormous number
    empty_kernel<<<4096, 2048>>>();

    // Check whether launch parameter is vaild
    cudaError_t kernel_launch_error = cudaGetLastError();
    if (kernel_launch_error != cudaSuccess) {
        printf("Kernel launch error: %s\n", cudaGetErrorString(kernel_launch_error));
    } else {
        printf("Success\n");
    }

    // Check whether error appears when kernel executing
    cudaError_t kernel_execute_error = cudaDeviceSynchronize();
    if (kernel_execute_error != cudaSuccess) {
        printf("Kernel execute error: %s", cudaGetErrorString(kernel_execute_error));
    } else {
        printf("Success\n");
    }

    return 0;
}