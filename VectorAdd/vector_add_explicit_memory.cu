#include <cuda_runtime_api.h>
#include <memory.h>
#include <cstdlib>
#include <stdio.h>
#include <ctime>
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

// explicit-memory-begin
void explicit_memory_example(int vector_length)
{

    // Pointers to host memory
    float* A = nullptr;
    float* B = nullptr;
    float* C = nullptr;
    float* comparison_result = (float*)malloc(vector_length * sizeof(float));

    // Pointers for device memory
    float* device_A = nullptr;
    float* device_B = nullptr;
    float* device_C = nullptr;

    // Allocate Host Memory using cudaMallocHost API.
    // This is best practice when buffers will be used for copies between CPU and GPU memory.
    cudaMallocHost(&A, vector_length * sizeof(float));
    cudaMallocHost(&B, vector_length * sizeof(float));
    cudaMallocHost(&C, vector_length * sizeof(float));

    // Initialize vectors on the host
    array_init(A, vector_length);
    array_init(B, vector_length);

    // start-allocate-and-copy
    // Allocate memory on the GPU
    cudaMalloc(&device_A, vector_length * sizeof(float));
    cudaMalloc(&device_B, vector_length * sizeof(float));
    cudaMalloc(&device_C, vector_length * sizeof(float));

    // Copy data to the GPU
    cudaMemcpy(device_A, A, vector_length * sizeof(float), cudaMemcpyDefault);
    cudaMemcpy(device_B, B, vector_length * sizeof(float), cudaMemcpyDefault);
    cudaMemset(device_C, 0, vector_length * sizeof(float));
    //end-allocate-and-copy

    // Launch the kernel.
    int threads = 256;
    int blocks = cuda::ceil_div(vector_length, threads);
    vector_add<<<blocks, threads>>>(device_A, device_B, device_C, vector_length);

    // Wait for the kernel to complete execution
    cudaDeviceSynchronize();

    // Copy results back to host
    cudaMemcpy(C, device_C, vector_length * sizeof(float), cudaMemcpyDefault);

    // Perform compution serially on CPU for comparision
    serial_vector_add(A, B, comparison_result, vector_length);

    // Confirm that CPU and GPU got the same answers
    if(is_vector_approximately_equal(C, comparison_result, vector_length)) {
        printf("Explicit Memory: CPU and GPU answers match\n");
    }
    else{
        printf("Explicit Memory: Error - CPU and GPU answers do not match\n");
    }

    // Clean Up
    cudaFree(A);
    cudaFree(B);
    cudaFree(C);
    cudaFreeHost(A);
    cudaFreeHost(B);
    cudaFreeHost(C);
    free(comparison_result);
}
// explicit-memory-end

int main(int argc, char** argv)
{
    int vector_length = 1024;
    if (argc >= 2) {
        vector_length = std::atoi(argv[1]);
    }
    explicit_memory_example(vector_length);

    return 0;
}
