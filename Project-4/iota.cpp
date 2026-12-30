
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

using Count = size_t;
using DataType = long long; // 64-bit on both Linux and Windows

const DataType DefalutStartValue = -6.0;
const Count TestSize = 1'000'000'000;
const Count NumCheckValues = 500;

int main(int argc, char* argv[]) {
    Count numValues = argc > 1 ? std::stoll(argv[1]) : TestSize;

    std::vector<DataType> values(numValues);

    DataType startValue = DefalutStartValue;
    std::iota(std::begin(values), std::end(values), startValue);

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
