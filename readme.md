
## History

- 2026/11/27, 10:06
  - Q2.D was overweighted: should be 4, not 5 in order to match moodle

## Meta-information

### Completion quiz

The completion quiz will not be open till 11:00.

### LLMs and agents

You are allowed to use:

- Copilot premium : i.e. the chat-bot provided by the university
- Any local model you choose to install and run on the lab machine

You can use them in any way you want to, but it is up to you how you do.
Many of the steps in this lab are quite simple, so you may find using
an agent to automate them if useful, or you may well prefer to do them yourself.
There are also some optional things (hint: correctness checking) which
are quite tedious, and could be prepared in parallel with the work that you are doing.

Be aware that running local llama.cpp _will also use the GPU_. This includes
both GPU RAM resources and GPU compute while answering questions. For
that reason I'm not steering you towards using local models here,
but you can absolutely do it if you find it useful.

## L1 : Install Lab7-CUDA-VM

There is a pre-prepared image at [AICE2004-Lab7-VM.wsl](https://sotonac-my.sharepoint.com/:u:/g/personal/dbt1c21_soton_ac_uk/IQCxnr_60hQUQpQTd0f4ibjjAYFv-gO-KzPSXJ4BWPN8Qro?e=qneXZJ) which contains:

- Basic development tools
- The minimal CUDA tools needed to compile and run CUDA programs (e.g. nvcc)

Download the image (it's ~3GiB) and install it with:
```
wsl --install --from-file THE_PATH_TO\AICE2004-Lab7-VM.wsl --name AICE2004-Lab7-VM
```

It is up to you whether you want to sandbox the VM, or to leave it with access to
your home directory. For this lab you will want to get your git.soton.ac.uk keys
inside the VM, but you won't need Iridis access.

While it is downloading and installing I suggest you read through the rest of the 
instructions to see what is coming.

### L1.1 : Look at the installed GPU

Check that the GPU can be seen from within the WSL instance:
```
nvidia-smi
```

This should print out basic information about:
- The NVidia driver version
- The CUDA version
- The installed GPU(s)
- Any processes which are currently using the GPU

Q1.1 : What is the version of CUDA supported by the driver?

### L1.2 : Compile and run a simple CUDA program

Run the Nvidia compiler with `nvcc --help`, and briefly scan through the command options.
There are lots of GPU specific options, but also quite a lot of options which
are compatible with a standard compiler like g++ or gcc.

Now compile and run the CUDA code from "An Easy Introduction to CUDA C and C++":

1. Create a file `saxpy.cu`
2. Paste in the code from the "A First CUDA C Program" section
3. Compiler the code with `nvcc`
4. Run the resulting program

Q1.2 : Which nvcc arguments map to "normal" gcc arguments? 
Q1.3 : What is the output of the saxpy program?

_Note: there is a very specific performance problem that occurs on the B32 lab machines that_
_I have tried, related to WSL2 and CUDA. It's possible this doesn't occur on all machines,_
_but you may see that the program takes a few seconds to start (usualy ~3 seconds), but the_
_wall-clock time is much greater than the user+kernel time. This appears to be due to CUDA driver_
_going idle when no processes are using it.
_A "fix" is to always be running a CUDA program in a background shell. For example, you can_
_run `watch -n 1 nvidia-smi` in a background shell, and this seems to keep the CUDA driver "awake"._
_It's also a fun way of watching CUDA processes come and go, and monitoring GPU power consumption..._

## L2 : Converting lab4 to use CUDA

### L2.1 : Create a new repository for the lab7 code in git.soton.ac.uk

Create a clone of this repository in
git.soton.ac.uk called "aice2004-2627-lab7-gpu-$USER", where $USER is your
university user name. It's up to you how you do this, you could:

- Fork, clone:
    1. Use the git.soton.ac.uk web interface to fork this repository to a new repository called "aice2004-2627-lab7-gpu-$USER"
        - Make sure to set the visibility to "Private"
    2. Clone the fork to your local machine
- Clone, rename, push (as in the previous lab):
    1. Create a new empty repository in git.soton.ac.uk called "aice2004-2627-lab7-gpu-$USER"
        - Make sure to set the visibility to "Private" (should be the default)
    2. Clone the lab4 repository to your local machine
    3. Add the new repository as a remote
    4. Push the code to the new repository

Either way you should end up with:

1. a new repository in git.soton.ac.uk called "aice2004-2627-lab7-gpu-$USER"
2. a local clone of the new repository on your machine

Add dbt1c21 as a "Reporter" to the new repository.

While you are in git.soton.ac.uk, check the repo for the previous lab6, and check that
dbt1c21 is a "Reporter" on that repository too - if not, please add as "Reporter".
(At the start of the previous lab I asked for "Guest", but didn't realise that "Guest"
can't see the actual code...)

Q2.1 : Is dbt1c21 a "Reporter" on the lab7 repository in git.soton.ac.uk?

Q2.2 : Is dbt1c21 a "Reporter" on the lab6 repository in git.soton.ac.uk?

## L2.2 : (Optional) Create a functional test script for the filter programme

(This is optional)

If it were me, I would create a simple shell or python script which can takes a filter
program as an argument, and then runs the filter program on a small set of test images,
and checks that the output is functionally correct.

Reference outputs could be created by:

- Extracting small sub-sequences from the given videos
- Running the original filter program on the small sub-sequences and capturing the outputs
- Running the program-under-test on the same small sub-sequences and comparing the outputs to the reference outputs

Test variations that will be considered under assessment checks are:

- Images at size 1280x720 and 720x432
- Frames from the start of the big buck bunny videos
- Number of frames of 1, 2, 3, 4, 8, 16, 32
- Repeats of 0, 1, 2, 3, 4, 8, 16, 32

It is up to you what you want to test though.

### L2.3 : Create a software filter with a kernel-like function

Create a new filter program `src/filter_kernel2d_sw.cpp` which is a copy of `src/filter.cpp`, except:

- It has a new function `filter_image_pixel` which has the signature:
  ```
  void filter_image_pixel(unsigned x, unsigned y, uint8_t *dest, const uint8_t *src, unsigned width, unsigned height);
  ```
- The function `filter_image` is rewritten to make use of `filter_image_pixel` to filter each pixel in the image.

Note: pay attention to the loop bounds. In the original filter.cpp the loops are over the "interior" pixels
in the range [1,width-1) x [1,height-1). You might consider it worth rewriting it to be over the full range [0,width) x [0,height), and have `filter_image_pixel` check for the boundary conditions. Up to you.

It is up to you to ensure that the new filter is functionally identical to the original filter.

### L2.4 : Adapt it to use tbb parallel_for

_(This should be straightforward, but if you get stuck on this, then move on to the next part, and come back to this later.)_

Create a new filter program `src/filter_kernel2d_tbb.cpp` which is a copy of `src/filter_kernel2d_sw.cpp`, except:

- The function `filter_image` uses `tbb::parallel_for` to filter the pixels in parallel.
- The parallel_for loop uses a `tbb::blocked_range2d` to describe the iteration space.

It is up to you to ensure that the new filter is functionally identical to the original filter.

### L2.5 : Migrate the filter to basic CUDA

Create a new filter program `src/filter_kernel2d_cuda_v1.cu` which is a copy of `src/filter_kernel2d_sw.cpp`, except:

- The function `filter_image_pixel` is rewritten as a CUDA kernel function with the signature:
  ```
  __global__ void filter_image_pixel(uint8_t *dest, const uint8_t *src, unsigned width, unsigned height);
  ```

- The function `filter_image` is rewritten to execute the kernel function on the GPU, including:

   1. Allocating GPU memory for the source and destination images
   2. Copying the source image from the host to the device
   3. Launching the kernel function with an appropriate 2D grid and 2D block size
   4. Copying the destination image from the device to the host

Hints:

- You may get warnings about calling `std::max` and `std::min` from device code. Read the warnings, and
  then decided whether to modify the kernel, or to apply the suggested compiler flags.
- I'd suggest updating the makefile to support `make bin/filter_kernel2d_cuda_v1`. An agent could help here.
- selecting the "best" block size can be a bit tricky - here I'd suggest using a 2D block size of 16x16 for 256 threads per block.
- Do _not_ try to make this version fast - just make it work.
- Performing memory allocation and copies over and over again in the is clearly inefficient, but for this version we are just trying to get it working.
- Don't forget to free the GPU memory at the end of the function.

### L2.6 : Optimising memory copies

(This part is a bit more complex than the previous parts. It is suggested that you get all of L2.1 to L2.5 working before attempting this part)

When performing many repeats of the filter there are two main inefficiencies:
- Repeatedly allocating and freeing GPU (and host) memory for the source and destination images
- Repeatedly copying the source image from the host to the device, and the destination image from the device to the host

Create a new filter program `src/filter_kernel2d_cuda_v2.cu` that addresses these inefficiencies.

You should aim for:
- Allocating GPU memory only once per image (not per repeat)
- Only copying the source image from the host to the device once per image (not per repeat)
- Only copying the destination image from the device to the host once per image (not per repeat)

There are also better possible version (not required), including:
- Allocating GPU memory only once at program startup
- Pipelining memory copies through the GPU, so that cudaMemcpy and kernel execution can be overlapped
- Changing kernel computational data-types
- Agglomerating multiple pixels into a single thread
These are not expected for this lab, but they are fun to try and can result in substantial performance improvements.

### L2.6 : Commit your results

At this stage you should have the new source files:

- `src/filter_kernel2d_sw.cpp`
- `src/filter_kernel2d_tbb.cpp`
- `src/filter_kernel2d_cuda_v1.cu`
- `src/filter_kernel2d_cuda_v2.cu`

(Optionally) your makefile should support building the targets:

- `bin/filter_kernel2d_sw`
- `bin/filter_kernel2d_tbb`
- `bin/filter_kernel2d_cuda_v1`
- `bin/filter_kernel2d_cuda_v2`

Commit your results and push to the remote repository in git.soton.ac.uk.

Assessment is based on:
- Your assessed level of the implementation
- The actual level of the implementation

Levels defined are:

- NoAttempt  : There is no file submitted, or the file is empty.
- Irrelevant : The implementation does not contain anything relevant to the specified method (e.g. it's just a copy and paste of the original filter.cpp with no relevant changes).
- Broken : There is an attempt at applying the method, but it doesn't work (e.g. it doesn't compile, or it crashes, or the output is always wrong).
- Partial : The implementation is a genuine attempt, it compiles, and under some circumstances it produces the correct output.
- Complete : The implementation is a genuine attempt, it compiles, and under all (reasonable) circumstances it produces the correct output.

Your assessed levels can be:

- NoAttempt : 20% for being honest.
- Broken : 40% for trying, but not succeeding.
    - 0% if the implementation is actually Irrelevant or NoAttempt.
- Partial : 60% for a genuine attempt which works under some circumstances.
    - 10% if it is Broken
    - 0% if it is Irrelevant or NoAttempt.
- Complete : 100% for something that works under all circumstances.
    - 40% if it is Partial
    - 10% if it is Broken
    - 0% if it is Irrelevant or NoAttempt.

Or if you prefer a table form of claimed vs actual levels for marking,
with the claimed level of functionality on the left, and the actual level
of functionality on the top:

|                | NoAttempt | Irrelevant | Broken | Partial | Complete 
|----------------|-----------|------------|--------|---------|---------
|NoAttempt       | 20%       | 20%        | 20%    | 20%     | 20%
|Broken          | 00%       | 00%        | 40%    | 40%     | 40%
|Partial         | 00%       | 00%        | 10%    | 60%     | 60%
|Complete        | 00%       | 00%        | 10%    | 40%     | 100%

Q2.A : (Weight 1) What is the level of src/filter_kernel2d_sw.cpp?

Q2.B : (Weight 2) What is the level of src/filter_kernel2d_tbb.cpp?

Q2.C : (Weight 4) What is the level of src/filter_kernel2d_cuda_v1.cu?

Q2.D : (Weight 4) What is the level of src/filter_kernel2d_cuda_v2.cu?

Q2.E : (Weight 1) What is the commit hash that you want this assessed at?
