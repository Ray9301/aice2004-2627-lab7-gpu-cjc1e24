#include <utility>
#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <cstdint>
#include <algorithm>

std::vector<uint8_t> read_from_stdin(unsigned width, unsigned height)
{
    std::vector<uint8_t> image(width*height);
    unsigned got = fread(image.data(), 1, image.size(), stdin);
    if(got==0){
        exit(0); // Normal end of input
    }
    if(got != image.size()){
        fprintf(stderr, "Error: expected %zu bytes, got %u bytes\n", image.size(), got);
        exit(1);
    }
    return image;
}

void write_to_stdout(const std::vector<uint8_t> & image)
{
    unsigned written = fwrite(image.data(), 1, image.size(), stdout);
    if(written != image.size()){
        fprintf(stderr, "Error: expected to write %zu bytes, wrote %u bytes\n", image.size(), written);
        exit(1);
    }
}

__global__ void filter_image_pixel(
    uint8_t *dest,
    const uint8_t *src,
    unsigned width,
    unsigned height)
{
    unsigned x = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned y = blockIdx.y * blockDim.y + threadIdx.y;

    if(x >= width || y >= height){
        return;
    }

    if(x == 0 || y == 0 ||
       x + 1 >= width || y + 1 >= height){
        dest[y * width + x] = 0;
        return;
    }

    double sum =
          0.7*src[(y-1)*width + (x-1)]
        + 2.3*src[(y-1)*width + x]
        + 0.7*src[(y-1)*width + (x+1)]
        + 2.3*src[y*width + (x-1)]
        + -12.0*src[y*width + x]
        + 2.3*src[y*width + (x+1)]
        + 0.7*src[(y+1)*width + (x-1)]
        + 2.3*src[(y+1)*width + x]
        + 0.7*src[(y+1)*width + (x+1)];

    dest[y*width + x] = fmax(0.0, fmin(255.0, sum));
}

void check_cuda(cudaError_t error)
{
    if(error != cudaSuccess){
        fprintf(stderr, "CUDA error: %s\\n",
                cudaGetErrorString(error));
        exit(1);
    }
}

std::vector<uint8_t> filter_image(
    const std::vector<uint8_t> &src,
    unsigned width,
    unsigned height,
    unsigned repeats)
{
    if(repeats == 0 || src.empty()){
        return src;
    }

    std::vector<uint8_t> dest(src.size());

    size_t bytes = src.size() * sizeof(uint8_t);

    uint8_t *d_src;
    uint8_t *d_dest;

    // Allocate GPU memory once
    check_cuda(cudaMalloc(&d_src, bytes));
    check_cuda(cudaMalloc(&d_dest, bytes));

    // Copy source image to GPU once
    check_cuda(cudaMemcpy(
        d_src, src.data(), bytes,
        cudaMemcpyHostToDevice
    ));

    dim3 block(16, 16);

    dim3 grid(
        (width + block.x - 1) / block.x,
        (height + block.y - 1) / block.y
    );

    // Perform all repeats on GPU
    for(unsigned i=0; i<repeats; i++){

        filter_image_pixel<<<grid, block>>>(
            d_dest, d_src, width, height
        );

        check_cuda(cudaGetLastError());

        // Swap source and destination pointers
        std::swap(d_src, d_dest);
    }

    // Copy final result to CPU once
    check_cuda(cudaMemcpy(
        dest.data(), d_src, bytes,
        cudaMemcpyDeviceToHost
    ));

    // Free GPU memory once
    check_cuda(cudaFree(d_src));
    check_cuda(cudaFree(d_dest));

    return dest;
}

int main(int argc, char *argv[])
{
    unsigned width = atoi(argv[1]);
    unsigned height = atoi(argv[2]);
    unsigned repeats = atoi(argv[3]);

    std::vector<uint8_t> image(width*height);

    while(1){
        image = read_from_stdin(width, height);
    
        image = filter_image(image, width, height, repeats);

        write_to_stdout(image);
    }

    return 0;
}

