# Versions:
- 2026/11/06, 11:50 :
  - Errors in random generation scripts for L1.6, causing size zero file.
  - Poor choice of parameters, meaning L1.6-a will be marked as correct.
- 2026/11/06, 10:21 :
  - Typo in L1.1:
    - `/etc/wls.conf` -> `/etc/wsl.conf`
- 2026/11/06, 9:50 :
  - The scripts were checked into git without the "x" execute bit 
  - Running `chmod u+x *.sh` should fix it
- 2026/11/06, 8:20 :
  - Correction to typo:
    - Section L1.3 : originally the text said:
      "- Omitting the first 1000 bytes in the stream:"
      but the associated command actually omitted the first 150,000 bytes, which was the intended effect.
      Text has be en corrected to match the command:
      "- Omitting the first 150,000 bytes in the stream:"
  - Note on marks weighting for lab questions.
  - Note on use of AI within lab. A summary is : 
    - Use of _local_ generative AI models is allowed, but specifically only models from Lab 2, so:
      - gemma-4-E2B-it-UD-Q4_K_XL
      - Qwen3.8-27B-Q4_0
    - Use of _online_ or _remote_ generative AI tools (Claude, ChatGPT, Github Copilot, etc)
      is not permitted for this lab.
- 2026/11/02 : Initial release

# Lab goals

The goals of the lab are to:
- introduce some simple yet effective parallelisation techniques for exploiting multi-core systems
- explore the interaction between data IO and processing 
- measure and compare speed-ups

Note that the actual image processing being done here is a bit
trivial, and mainly chosen to provide a simple platform with
which to play around with scaling.

# Assessment

The lab is out of 25 marks, with the following weighting:
- Preparation quiz : 40% (10/25)
- Completion quiz : 60% (15/25)
  - In the completion quiz the questions are worth different amounts of marks.

# Use of generative AI tools

A natural question that came up is "can we use AI for this, given this follows from lab 2",
which I meant to put in originally and forgot. The answer is yes, but with some restrictions.

Use of _local_ generative AI models is allowed, but specifically only models from Lab 2, so:
- gemma-4-E2B-it-UD-Q4_K_XL
- Qwen3.8-27B-Q4_0
It doesn't matter whether you use `pi`, or the local web interface, or some other agent,
but the models need to be local and specifically one of those two tools.

Use of _online_ or _remote_ generative AI tools (Claude, ChatGPT, Github Copilot, etc)
is not permitted for this lab.

Essentially: if you want to use AI that is ok (and you'll be using it more over following
labs in a more structured way), but we don't want you to use frontier models that can
just one-shot solutions for you so you don't do anything or learn anything.

Also, if your scripting knowledge from AICE1006 is decent, then for this lab you are just
as likely to find it faster to do things manually.

Places you _may_ find local AI useful are:

- Automating the creation of scripts to perform experiments in L1.6. The small gemma4 model
  is reasonably good at this. Qwen tends to overthink things by default, and will be slower than you are.

- Designing and implementing the alternative method in L1.7.

But remember that you are responsible for whatever you submit, regardless of if an AI helped.

# Preparation

## P1 : Environment

You can do the preparation on any machine which has a c++ compiler.
This can be your own computer or a university machine.
The prep can be done under any operating system, though
it is recommended to use a command-line Posix-like environment,
as during the lab you'll be using WSL under Windows on
the lab machines.

The instructions for preparation will refer to tools and
commands that are available on a Posix-like command line
with a bash or csh-like shell.

If you wish to use alternative shells like `cmd.exe`,
Powershell, or (insert random shell here), then it should
still be possible in principle, but you'll need to adapt
to things like the names of C++ compilers and might need
to play around at bit more to get things linking.

## P2 : Complexity

When referring to big-O complexity in this lab it is
the common engineering practise of finding a tight enough
simplified upper bound to be useful, even if it's not necessarily
strict big-Theta.
For example, if you claimed that quick-sort was O(2^n)
you would be technically correct (the best kind!), but
it is not a useful statement in practise and would cause
you to fail a technical interview.

## P3 : Automation and tools

You are strongly encouraged to think back to Data Analytics
when doing this, including things like redirection, shell
scripting for loops, and filtering using tools like grep.
It will make life a lot easier, and avoid you typing things
in over and over, then copy and pasting fragments of output.
In principle this lab can be done without any shell-scripting,
but it's designed to be slightly painful and slow if you choose
to avoid using automation. You may wish to brush up on shell
scripting, pipes, and redirection from AICE1006.

## P4 : Examining the source code

Clone the repository at [https://git.soton.ac.uk/aice2004/aice2004-2627-lab4-multi-core](https://git.soton.ac.uk/aice2004/aice2004-2627-lab4-multi-core), for example with:
```
$ git clone https://git.soton.ac.uk/aice2004/aice2004-2627-lab4-multi-core.git
$ cd aice2004-2627-lab4-multi-core
```

Read the source file `src/filter.cpp` and look at the loops and function calls.

- What do the command line arguments represent?

- What are the main loops in the program?

- How does data flow between the functions?

## P5 : Compiling and running

The commands in this section all assume that you are in a command-line
shell with working directory set to the base directory of the
cloned repo. For example, if you do:
```
$ ls .
```
You should see a listing including directories `bin` and `src`,
and files `readme.md` and `Makefile`.

Depending on which shell and OS you are using, one of the commands in this
preparation may make your shell appear to crash or lock-up. This is
really not a problem - just start another shell in the same directory,
or you can try the [ancient knowledge](https://unix.stackexchange.com/questions/79684/fix-terminal-after-displaying-a-binary-file)
to try to recover the shell.

Compile the program `src/filter.cpp` into a binary called `bin/filter`.
There is a makefile included in the repo which will
build the program using g++, so if using command
line tools you can run:
```
$ make bin/filter
```

To get a bettter understanding of error modes that might happen later,
trying running the programme in the following ways, and see what happens
(or if you are confident you can just do this by inspection and knowledge
from AICE1006 and AICE1007 - there is no trick behaviour here):

1. Run the programme with no arguments:
    ```
    $ bin/filter
    ```

2. Run the programme with given arguments:
    ```
    $ bin/filter 400 300 1
    ```

3. The file `data/random_400x300.bin` contains 120,000 bytes of
  random binary data. Send the data as input to the programme
  using:
    ```
    $ < data/random_400x300.bin bin/filter 400 300 1
    ```

4. Redirect the output to a file called `output/random_400x300_repeat1.bin` :
    ```
    $ < data/random_400x300.bin bin/filter 400 300 1 > output/random_400x300_repeat1.bin
    ```

## P6 : Initial information on TBB

In this lab we will use TBB, which is a C++ library for exploring multi-core parallelism.
The library is part of the oneAPI from Intel, and so is referred to as both "oneTBB"
and just "TBB".

Read the following web-pages:

- https://www.intel.com/content/www/us/en/docs/onetbb/get-started-guide/2023-2/overview.html
- https://www.intel.com/content/www/us/en/docs/onetbb/developer-guide-api-reference/2023-2/onetbb-benefits.html
- https://www.intel.com/content/www/us/en/docs/onetbb/developer-guide-api-reference/2023-2/parallel-for-002.html
- https://www.intel.com/content/www/us/en/docs/onetbb/developer-guide-api-reference/2023-2/lambda-expressions.html
- https://oneapi-spec.uxlfoundation.org/specifications/oneapi/v1.1-rev-1/elements/onetbb/source/algorithms/functions/parallel_for_func
- https://oneapi-spec.uxlfoundation.org/specifications/oneapi/v1.1-rev-1/elements/onetbb/source/algorithms/functions/parallel_invoke_func

(Obviously you can read a lot more if you wish).

## P7 : Managing multiple environments 

You've used WSL2 in lab machines (this year and last), most of you will have
used various shells on your own laptops and desktops, and some (all?) of you
will have used `uglogin.ecs.soton.ac.uk`. All of these environments have
different configurations, different compilers, and different libraries.
The environments will also have different levels of access to resources,
such as whether they can access your local files, access git repositories,
access the internet, and so on.

As part of this lab and the following labs we'll be looking a bit at managing
and isolating different environments, for three main reasons:

- Creating repeatable environments with known settings for experiments, such as the WSL2 VM you will create for this lab

- Creating isolated environments for running semi-trusted and untrusted code, such as the agents in later labs

- Adapting to and customising environments provided by someone else, such as the iridis machines

One way in which we'll be doing this is through the use of virtual machines, and in particular WSL2 virtual
machines on the lab machines. The reasons for doing this are:

- The machines run windows, and it's the easiest way to get a Linux environment on them

- WSL2 virtual machines are pretty easy to set up and the WSL2 framework is already installed on the lab machines

- In their default mode they provide some nice integration features between the guest VM and the host machine, such
  as being able to read/write files on the host machine, or pop up GUI windows from within the VM.

- With some configuration they can be made more isolated by disabling the integration points between VM and host,
  making it more difficult for a rogue agent to damage the host machine.

As part of this lab you'll be creating a throwaway WSL2 virtual machine for the lab, and as part of that
creation process you'll be asked for a username and password. Ultimately it is up to you which
username and password you choose, but some suggestions are:

-   Choose your user-name the same as your university login. This makes it clear that within the
    VM you are still acting as the same user - you can potentially read/write files on the host
    system and in OneDrive from within the VM, so you still have a lot of the same permissions
    as the "outer" university user. It also means that if you ssh to other university machines
    from within the VM the ssh client will by default use your university username, which is convenient.

-   Choose your password _different_ to your university login. Your university password is a very
    high value credential, so you want to avoid typing it into other systems where possible. WSL is
    setup so that you can always log in to your own VMs without typing this password, and the main use
    of the password is to allow you to use `sudo` to run commands as root _within_ the VM.
    
One approach some people use is to have a standard password that they re-use within throwaway VMs
which are not connected to the outside world. This is appropriate when the VM is not going to be
running any servers (i.e. not listening for incoming connections), so the only way into the VM
is to already be logged into the host machine. We also know from the last lab that there is a default
firewall on the lab machines blocking incoming connections, so even if your VM did try to listen on
a socket, no-one outside the host machine could connect to it.

In later labs we'll want to create VMs that can host semi-trusted agents, so you want the 
password to be complex enough that an agent can't guess it. A classic pattern of agents
when trying to be "helpful" is to try to impersonate the user, or to give themselves sudo
privileges - not for malicious reasons, but just because they consider it important to achieve
the set goal. 


# Lab

## L1 : Environment setup

You should do this lab using a B32 lab PC.

### L1.1 : Creating a dedicated VM for the lab

Download the file `ubuntu-26.04.1-wsl-amd64.wsl`, which provides a base image for an Ubuntu 26.04 image,
and is available from:

- Downloaded from Canonical (the people who release Ubuntu) : https://ubuntu.com/download/wsl
   - Hit the "Download" button for Intel or AMD 64-bit
   - Download should start automatically
- Snapshot in OneDrive : https://sotonac-my.sharepoint.com/:u:/g/personal/dbt1c21_soton_ac_uk/IQBuTIBWL3nBTIdBYXlfmlPyAWtU7H2G-REffMiFOIAQF-w?e=R08cPL
  - Visit the page and use the download button

This file is about 400MB, and should take less than a minute to acquire on the lab machine.

From within a windows terminal (i.e. `cmd.exe` or `powershell`) use the `wsl` command to
create a new WSL VM based on the image you just got:
```
wsl --install --from-file WINDOWS_PATH_TO\ubuntu-26.04.1-wsl-amd64.wsl --name AICE2004-Lab4
```
This should run the WSL VM installation environment, as you've seen in other labs. Set your
username and a password, remembering the discussion from prep. 

You should have ended up dropped within a standard bash prompt inside your new
machine - if you've already exited out, use `wsl -d AICE2004-Lab4` to get back in.
The prompt should look like `${WSL_USER}@${HOSTNAME}:${SOME_PATH} \$` where:
- `$WSL_USER` : is the user name you chose at setup (which is the same `$UNI_USER` if you followed the suggestions)
- `$HOSTNAME` : is the name of your lab machine
- `${SOME_PATH}` : is the current working directory. Most likely it will be of the
  form `/mnt/c/Users/...`, reflecting the working directory of the windows command
  prompt you used to launch the WSL VM.

Within the machine should be able to perform `cd /mnt/c/Users/${UNI_USER}` and see the
contents of your home directory on the host machine. This is because by default
WSL2 automatically maps each windows drive into the VM under `/mnt`, so that for example the C drive is available at `/mnt/c`.
For this lab the automatic mapping via `/mnt` is an advantage, as it makes it
easy to copy files into or out of the VM from the inside. But it's also potentially
a security risk in the future when we want to run untrusted code or agents in a VM,
as it provides an immediate break-out point.

Exit out of the WSL machine using `exit`, so that you are back in the windows prompt.

Run `wsl --list` to list all WSL2 machines, and you should see `AICE2004-Lab4`
listed, possibly alongside other VMs if you've used the lab machine before or
have created other instances.

To get back into this VM specifically, make sure you specify the name of the machine
when using wsl:
```
wsl -d AICE2004-Lab4
```

To avoid getting confused which VM you are working with, it is useful to
give yourself visual cues to remind yourself. One option is to change
the hostname of the VM, to get a specific prompt. We saw above that the
default HOSTNAME of the VM is going to be the same as the lab machine.
You can change it to something more descriptive, for example `AICE2004-Lab4-VM`:

**NOTE**: _Originally there was a typo of `/etc/wls.conf` rather than `/etc/wsl.conf`._

1. Log into the VM (i.e. `wsl -d AICE2004-Lab4`)

2. Edit the file `/etc/wsl.conf` to include the following:
    ```
    [network]
    hostname = WHATEVER_YOU_WANT_THE_VM_TO_THINK_ITS_NAME_IS
    generateHosts = false
    ```
    You will need to use `sudo` to edit this file.

3. Exit the VM and terminate it using `wsl --terminate AICE2004-Lab4`

4. Log back into the VM using `wsl -d AICE2004-Lab4` and check the prompt. It should
   now show the new hostname as WHATEVER_YOU_WANT_THE_VM_TO_THINK_ITS_NAME_IS.

Remember that you should treat any files in this WSL environment as
temporary - anything you want to keep should be backed up, either
by manually copying out at the end of the lab, or pushing up to
a git repo. 

### L1.2 : Setting up the build environment

Update the apt package lists:
```
$ sudo apt update
```
(Note that this will prompt for the password used when creating the VM).

Ensure you have standard c++ build tools installed:
```
$ sudo apt install build-essential
```

We are also going to make use of a few extra tools and packages:
- `TBB` : The C++ TBB library used for parallelism.
- `ffmpeg` : Used to decode, encode, and display video.
- ImageMagick : Used to decode, encode, and transform pictures.
- GNU `parallel` : Used to run lots of commands in parallel on the shell

Install the extra packages:
```
$ sudo apt install libtbb-dev ffmpeg imagemagick parallel
```

Clone the lab repo into this VM, as during the prep.

Note: think about which directory you want to be in when you do the clone. Some
choices you have are:

- `/mnt/c/Users/$USER` - The default directory when you login to WSL, which maps to the C drive of your local windows machine.
- `~` or `/home/$USER` - The home directory within the VM, which is completely inside the VM's filesystem.
- `/mnt/c/Users/$USER/OneDrive` (or equivalent) Your OneDrive directory which is synced to the cloud.

For performance and portability reasons I would personally always use `~`, but it is up to you to
think through the implications.

## L1.3 : Video tools

*NOTE*: (2026/11/06, 9:50) The scripts were accidentally checked in without the execute bit set.
If you see:
```
-bash: ./bunny_src_720x432.sh: Permission denied
```
then make them executable with:
```
chmod u+x *.sh
```

The script `./bunny_src_720x423.sh` streams the video file `data/big_buck_bunny_scene_720x432.mp4`
to `stdout` as a stream of 720x423 8-bit pixel frames.

The script `./gray_play.sh` reads a stream of 8-bit pixel frames from `stdin` and displays
them in a pop-up window. The width and height of the frames is given as two command-line
parameters to the script.

Decode the video into a binary file `output/big_buck_bunny_scene_720x432.bin`,
then play it back using `./gray_play.sh`:
```
$ ./bunny_src_720x432.sh > output/big_buck_bunny_scene_720x432.bin
$ < output/big_buck_bunny_scene_720x432.bin ./gray_play.sh 720 432
```
You should see a window pop up which plays a clip from Big Buck Bunny.

Note: this is actually a GUI window appearing from _inside_ the WSL VM.
This is an example of the integration WSL2 provides, as effectively there
is a network server running in the host window which allows GUI programs
inside the client to connect to it and display the GUI.

Note that we can also achieve this in a single command-line using `;` to sequence commands:
```
$ ./bunny_src_720x432.sh > output/big_buck_bunny_scene_720x432.bin ; <output/big_buck_bunny_scene_720x432.bin ./gray_play.sh 720 432
```
This is still two distinct commands though, that run sequentially.

We can also stream the video straight to the player using a pipeline:
```
$ ./bunny_src_720x432.sh | ./gray_play.sh 720 432
```

The data flowing through the pipeline is a stream of frames with one byte per
pixel and no additional headers or metadata. The only way the player knows
the width and height of the frames is from the command-line arguments.

You can see the impact of this by trying to play the video with the wrong width or height
and seeing how it affects the output. For example, try running:

- Reducing the width by 1:
  ```
  $ ./bunny_src_720x432.sh | ./gray_play.sh 719 432
  ```

- Reducing the height by 1:
  ```
  $ ./bunny_src_720x432.sh | ./gray_play.sh 720 431
  ```

- Omitting the first 150,000 bytes in the stream:
  ```
  $ ./bunny_src_720x432.sh | tail -c +150000  | ./gray_play.sh 720 432
  ```

The tool [`pv`](https://linux.die.net/man/1/pv) can be used to monitor the data flowing through a pipeline.
Insert it into the pipeline between the source and the player to monitor data rate and the total data
transferred:
```
$ ./bunny_src_720x432.sh | pv | ./gray_play.sh 720 432
```
Each frame is 720x432=311,040 bytes, so from total data sent you can work out how
many frames have been sent, and from the current data rate you can work out the
frame rate. The bandwidth reported by `pv` in this direct source to sink pipeline
represents the "real-time" requirements of the system. The source will not try to
play frames faster than the frame-rate of the underlying video, so the bandwidth
you see here is the upper bound. You may find this useful later on when you get
bored seeing exactly the same video clip over and over again, and trying to
guestimate what the frame-rate is.

  
Build the filter program binary `bin/filter`, and add it within your pipeline:
```
$ ./bunny_src_720x432.sh | bin/filter 720 432 1  | ./gray_play.sh 720 432
```

Use the `time` shell built-in to time the pipeline with a larger values of `repeats=10`:
```
$ time ./bunny_src_720x432.sh | bin/filter 720 432 10  | ./gray_play.sh 720 432
```
The command prints out 3 components:
- User time : the number of seconds the process spent executing user code
- System/Kernel time : the number of seconds the process spent inside the OS kernel
- Real/Total time : the number of wall-clock seconds from the start to the finish of the process

(There is a difference between the bash built-in `time`, and programs like `/usr/bin/time`.
In Ubuntu you should get bash as a shell and the `time` builtin by default.)

You can also time just one process within the pipeline using parenthesis
to create a sub-shell, e.g.:
```
$ (time ./bunny_src_720x432.sh) | (time bin/filter 720 432 10)  | (time ./gray_play.sh 720 432)
```

Run the pipeline for binary power values of repeat from 1, 2, 4, ... up to 256,
collecting the User, System, and Real times for the source, filter, and
display as you go. You may wish to script this process, either by using a simple
for loop on the command line, or by copying and pasting the command 8 times into a shell-script.
Or you can type it in 8 times individually if you wish.

Hint: if you look at the documentation for `time` in bash, then it
describes the `TIMEFORMAT` variable which can control what gets printed.
Try for example `(TIMEFORMAT='WIBBLE: real=%R user=%U sys=%S'; ls)`.

## L1.4 : Pipelining the loop using multi-processing

The core of the filter program is
```c
while(1){
    read_from_stdin(image);

    for(unsigned i=0; i<repeats; i++)
        image = filter_image(image, width, height);

    write_to_stdout(image);
}
```

We could also implement this as:
```c
while(1){
    read_from_stdin(image);

    // Do the first repeats/2 iterations
    for(unsigned i=0; i<repeats/2; i++)
        image = filter_image(image, width, height);

    // Do the second repeats/2 iterations
    for(unsigned i=repeats/2; i<repeats; i++)
        image = filter_image(image, width, height);

    write_to_stdout(image);
}
```

By the same argument, we could take a call to the program with repeats=64:
```bash
$ ... | bin/filter 720 432 64 | ...
```
and replace with two calls to the program which each do 32 repeats,
and pipe the output of the first into the input of the second:
```bash
$ ... | bin/filter 720 432 32 | bin/filter 720 432 32 | ...
```
or we could replace it with four calls to the program which each do 16 repeats:
```bash
$ ... | bin/filter 720 432 16 | bin/filter 720 432 16 | bin/filter 720 432 16 | bin/filter 720 432 16 | ...
``` 
or eight calls to the program which each do 8 repeats:
```bash
$ ... | bin/filter 720 432 8 | bin/filter 720 432 8 | bin/filter 720 432 8 | bin/filter 720 432 8 | \
  bin/filter 720 432 8 | bin/filter 720 432 8 | bin/filter 720 432 8 | bin/filter 720 432 8 | ...
```

Evaluate this approach for a total overall of 64 repeats, with 1, 2, 4, and 8 calls to the filter program.
Capture the User, System, and Real times for each of the three programs in the pipeline, and also look
at the effective frame-rate that you are seeing (you can be a bit subjective about this).

The results may be slightly counter-intuitive compared to what was stated in lectures, but bear in
mind that we effectively have network connections between each program in the pipeline, via a unix pipe.
Unix pipes have a limited buffer size, and once one programe has filled up the buffer, it can't make any
more progress until the next program empties the buffer. You might compare this with the behaviour of
TCP, which dynamically negotiates the size of it's buffer based on network congestion.

There is a unix program [buffer](https://linux.die.net/man/1/buffer) (not installed by default)
which can be inserted into the pipeline to mostly relieve this problem. Think about how it
should be inserted into the pipeline, and try it out. Does it help?

## L1.5 : Parallelising the loop

Create a new source file called `src/filter_par_for.cpp` by copying the
file `src/filter.cpp`. Note that the `Makefile` already contains a
target for `bin/filter_par_for.cpp`, so you can compile it using:
```
$ make bin/filter_par_for
```

Modify the source file so that it:

1. Includes the appropriate header file for parallel_for
2. Uses `tbb::parallel_for` to accelerate the _outer_ loop of `filter_image`

You may also need to modify the makefile so that it adds `-ltbb` to the
compilation command for `bin/filter_par_for`, but it's worth trying to
compile first anyway to see what any errors look like.

Run the parallelised version with `repeats` 128 in a pipeline while also timing it:
```
$ time ./bunny_src_720x432.sh | bin/filter_par_for 720 432 128  | ./gray_play.sh 720 432
```
Also observe the CPU utilisation using a process monitor. This could include:

- `top` or `htop` from within another shell in the same WSL VM.
- Using task manager from Windows.

How is the CPU utilisation changing between the original and parallelised versions? 

## L1.6 : Evaluating performance

In order to get a better picture of the speed-up due to parallelism
it is useful to remove factors such as decoding files and displaying
them. We can do this with a few utilities:

- The file `/dev/urandom` is a fake/pseudo file which contains an infinite source of random bytes
- The file `/dev/null` is a fake/pseudo file which absorbs any written data and throws it away
- The program `head` reads the start of a file up to a certain limit of bytes or lines, then discards the rest.
   - More specifically `head -c N` reads the first `N` bytes from `stdin` and copies them to `stdout`.

*NOTE*: Originally this would create empty files. Check your files actually have the correct size
using `ls -la output`.

Given a number of bytes `N`, we can create random data of any size using:
```
$ < /dev/urandom head -c 128 > output/random_128.bin
```
or equivalently:
```
$ head -c 128 /dev/urandom > output/random_128.bin
```

We can then run a filter on the file using:
```
$ <output/random_128.bin bin/filter 8 8 1 > /dev/null
```

### L1.6.1 : Scaling with square image size

*Note$: these parameters were poorly chosen, so you won't see enough differences without using
`time` techniques that would be unreasonable for you to be able to apply. As a result L1.6-a
will be marked as correct.

Create binary files of the form `output/random_N.bin` for `N` of size 64, 256, 1024, 4096, ...,  1048576, 4194304  (so nine values in total).

Run both the original filter and the parallel filter
for each `N` with `width`=`height`=`sqrt(N)` and 'repeats'=64.
The program should take input from `output/random_${N}.bin` and
send output to `/dev/null`.

For each value of N and the sequential and parallel filters, capture:
- The total CPU time user (user + kernel)
- The wall-clock execution time

You should also calculate:
- The CPU utilisation percentage
- The speed-up of the parallel version over the original version

Hint: if you are scripting this, you may wish to look at `/usr/bin/time`,
which offers more choices for how to output the results compared to the
bash builtin `time`. For example, it can print in comma separated forms.

Record the results in your logbook, in a text file, in a spreadsheet,
or some other persistent method.

### L1.6.2 : Scaling with number of repeats

Now pick the file `output/random_1048576.bin` and sweep `repeats` over 0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024 with `width`=`height`=1024.

As before, for each value of `repeats` and the sequential and parallel filters, capture:
- The total CPU time (user + kernel)
- The wall-clock execution time

You should also calculate:
- The CPU utilisation percentage
- The speed-up of the parallel version over the original version

### L1.6.3 : Scaling with image shape

Staying with the file `output/random_1048576.bin`, set `repeats` to 64 and vary `width` over 4,8,16,...,262144,
while varying `height` from 262144,...,16,8,4 so that `width` * `height` = 1048576.

As the experiment runs, think about what you would expect to see from a pure big-O analysis of the program,
versus what you expect to see in practise. Also think about how both the parallel and sequential versions
will be affected differently by the aspect ratio of the image, and where you would expect to see the
biggest speed-up.

## L1.7 : Overlapping IO and processing

_Note - this part is a bit more advanced, and you may or may not be able to get it working._
_I'd recommend completing the quiz answers for the rest of the lab first, then coming back_
_to this part._

In L1.4 we saw that we could split a single call to the filter program int multiple calls,
using pipelining to connect them together. However, the speed-up that can be achieved is quite
limited. We can explain this in two ways:

- The fixed network buffering between the processes means that a process writing into a pipe
  will get blocked untill the next process in the pipeline reads enough data to free up the pipe.

- The filter program has a sequential top-level loop, with the body of the loop
  performing `read -> process -> write -> read -> process -> write -> ...`. 

The TBB APIs you've already encountered provide a way to overlap IO and processing,
if you think about applying pipelining _within_ the process. In the ideal case we
would be performing the read, process, and write in parallel, so that IO is not
blocked by processing, and processing is not blocked by IO.

Create a `file src/filter_pipelined.cpp` by copying the file `src/filter.cpp`. Note that
the `Makefile` already contains a target for `bin/filter_pipelined.cpp`.

Your goal is both to make sure it is correct, and also to try to get a speed-up over
the original version. There are some subtle details around processing the first
few frames and draining the last few frames that are worth thinking about.

The file should be compileable in the same environment we're using for this
lab, and be compatible with the same command-line arguments as the original filter program.

## L1.8 : Conclusion

For a lab about parallelising code you'll notice that this involved
only some small modifications to make the code parallel, then a lot
of trying to measure and work out when the parallelism is effective.
(From a dry run before the lab it is probably also too easy/short, but
never mind - better under than over)

Some things that were not explicitly tested, but are worth thinking
about are:

- Timing the entire process presents some problems, both in terms of the
  limited resolution (how often did you see a time of 0?), and the overheads
  (are we measuring extra factors that add offsets and noise?)

- How do we actually assess correctness of the parallelised version?
  Note that are able to dump the output to a file, and there is a tool
  called `diff`, so we could easily automate this.

- How else could you parallelise this? `parallel_for` is a good starting
  point here, but what other patterns could be used, particularly given:
  - we are repeatedly applying the same function to each frame
  - each frame is processed independently
  This kind of streaming processing is so common that TBB might even have
  a specific API for handling it...
