/*
This is my first CUDA programming works.
*/

#include <cuda_runtime_api.h>
#include <memory.h>
#include <cstdlib>
#include <ctime>
#include <stdio.h>
#include <cuda/cmath>

// Execute vector addition on GPU
__global__ void vector_add(float* A, float* B, float* C, int vector_length)
{
    int work_index = threadIdx.x + blockDim.x * blockIdx.x;

    if (work_index < vector_length) {
        C[work_index] = A[work_index] + B[work_index];
    }
}

// Initialize vector
void array_init(float* A, int length)
{
    std::srand(std::time({}));
    for (int i = 0; i < length; i++) {
        A[i] = rand() / (float)RAND_MAX;
    }
}

// Execute vector addition on CPU
void serial_vector_add(float* A, float* B, float* C, int length)
{
    for (int i = 0; i < length; i++) {
        C[i] = A[i] + B[i];
    }
}

// Determine if results of vector addition executed on GPU and CPU are same
bool is_vector_approximately_equal(float *A, float* B, int length, float epsilon = 0.00001)
{
    for (int i = 0; i < length; i++) {
        if (fabs(A[i] - B[i]) > epsilon) {
            printf("Index %d mismatch: %f != %f", i, A[i], B[i]);
            return false;
        }
    }
    return true;
}

// unified-memory-begin
void unified_memory_example(int vector_length)
{

    // Pointers to memory vectors
    float* A = nullptr;
    float* B = nullptr;
    float* C = nullptr;
    float* comparison_result = (float*)malloc(vector_length * sizeof(float));

    // Use unified memory to allocate buffers
    cudaMallocManaged(&A, vector_length * sizeof(float));
    cudaMallocManaged(&B, vector_length * sizeof(float));
    cudaMallocManaged(&C, vector_length * sizeof(float));

    // Initialize vectors on the host
    array_init(A, vector_length);
    array_init(B, vector_length);

    // Launch the kernel.
    // Unified memory will make sure A, B, and C are accessible to the GPU
    int threads = 256;
    int blocks = cuda::ceil_div(vector_length, threads);
    vector_add<<<blocks, threads>>>(A, B, C, vector_length);

    // Wait for the kernel to complete execution
    cudaDeviceSynchronize();

    // Perform compution serially on CPU for comparision
    serial_vector_add(A, B, comparison_result, vector_length);

    // Confirm that CPU and GPU got the same answers
    if(is_vector_approximately_equal(C, comparison_result, vector_length)) {
        printf("Unified Memory: CPU and GPU answers match\n");
    }
    else{
        printf("Unified Memory: Error - CPU and GPU answers do not match\n");
    }

    // Clean Up
    cudaFree(A);
    cudaFree(B);
    cudaFree(C);
    free(comparison_result);
}
// unified-memory-end

int main(int argc, char** argv)
{
    int vector_length = 1024;
    if (argc >= 2) {
        vector_length = std::atoi(argv[1]);
    }
    unified_memory_example(vector_length);

    return 0;
}
