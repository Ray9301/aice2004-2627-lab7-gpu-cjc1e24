#include <cstdio>
#include <cstdlib>
#include <vector>
#include <cstdint>
#include <algorithm>
#include <tbb/parallel_for.h>
#include <tbb/blocked_range2d.h>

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

void filter_image_pixel(unsigned x, unsigned y,
                        uint8_t *dest, const uint8_t *src,
                        unsigned width, unsigned height)
{
    double sum =   0.7*src[(y-1)*width + (x-1)] +   2.3*src[(y-1)*width + x] + 0.7*src[(y-1)*width + (x+1)]
                 + 2.3*src[y*width + (x-1)]     + -12.0*src[y*width + x]     + 2.3*src[y*width + (x+1)]
                 + 0.7*src[(y+1)*width + (x-1)] +   2.3*src[(y+1)*width + x] + 0.7*src[(y+1)*width + (x+1)];

    dest[y*width + x] = std::max(0.0, std::min(255.0, sum));
}

std::vector<uint8_t> filter_image(
    const std::vector<uint8_t> &src,
    unsigned width, unsigned height)
{
    std::vector<uint8_t> dest(src.size());

    if(width < 3 || height < 3){
        return dest;
    }

    tbb::parallel_for(
        tbb::blocked_range2d<unsigned>(1, height-1, 1, width-1),
        [&](const tbb::blocked_range2d<unsigned> &r){
            for(unsigned y=r.rows().begin(); y<r.rows().end(); y++){
                for(unsigned x=r.cols().begin(); x<r.cols().end(); x++){
                    filter_image_pixel(
                        x, y, dest.data(), src.data(), width, height
                    );
                }
            }
        }
    );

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
    
        for(unsigned i=0; i<repeats; i++){
            image = filter_image(image, width, height);
        }

        write_to_stdout(image);
    }

    return 0;
}

