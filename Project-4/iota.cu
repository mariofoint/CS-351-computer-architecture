
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

#define DEBUG
#include "CudaCheck.h"

using Count = size_t;
using DataType = long long; // 64-bit on both Linux and Windows

const DataType DefaultStartValue = -6.0;
const Count TestSize = 1'000'000'000;
const Count NumCheckValues = 500;

//
//  compute kernel iota: each thread writes one element of the array.
//
//  The index is 64-bit because a 32-bit int overflows past 2^31 elements.
//

__global__
void iota(size_t n, DataType* values, DataType startValue) {
    size_t i = static_cast<size_t>(blockIdx.x) * blockDim.x + threadIdx.x;
    if (i >= n) return;

    values[i] = static_cast<DataType>(i) + startValue;
}

int main(int argc, char* argv[]) {
    Count numValues = argc > 1 ? std::stoll(argv[1]) : TestSize;

    std::vector<DataType> values(numValues);

    size_t numBytes = numValues * sizeof(DataType);

    DataType* gpuValues;
    CUDA_CHECK_CALL(cudaMalloc(&gpuValues, numBytes));

    CUDA_CHECK_CALL(cudaMemcpy(gpuValues, values.data(), numBytes, cudaMemcpyHostToDevice));

    DataType startValue = DefaultStartValue;

    int chunkSize = 256;
    int numChunks = static_cast<int>((numValues + chunkSize - 1) / chunkSize);
    CUDA_CHECK_KERNEL( (iota<<<numChunks, chunkSize>>>(numValues, gpuValues, startValue)) );

    CUDA_CHECK_CALL(cudaMemcpy(values.data(), gpuValues, numBytes, cudaMemcpyDeviceToHost));
    CUDA_CHECK_CALL(cudaFree(gpuValues));

    Count step = numValues / NumCheckValues;
    for (Count i = 6, n = 0; i < numValues && n < NumCheckValues; ++n, i += step) {
        DataType checkValue = startValue + static_cast<DataType>(i);

        if (values[i] != checkValue) {
            std::cerr << "Values do not match for position " << i << ": "
                << values[i] << " != " << checkValue << "\n";
            exit(EXIT_FAILURE);
        }
    }
}
