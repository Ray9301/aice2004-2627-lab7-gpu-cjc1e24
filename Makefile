LDLIBS +=

bin/filter : src/filter.cpp
	mkdir -p bin
	g++ $(CPPFLAGS) -O3 -o bin/filter src/filter.cpp $(LDFLAGS) $(LDLIBS)

bin/filter_par_for : src/filter_par_for.cpp
	mkdir -p bin
	g++ $(CPPFLAGS) -O3 -o bin/filter_par_for src/filter_par_for.cpp $(LDFLAGS) $(LDLIBS)

bin/filter_pipelined : src/filter_pipelined.cpp
	mkdir -p bin
	g++ $(CPPFLAGS) -O3 -o bin/filter_pipelined src/filter_pipelined.cpp $(LDFLAGS) $(LDLIBS)


bin/filter_kernel2d_sw: src/filter_kernel2d_sw.cpp
	mkdir -p bin
	g++ $(CPPFLAGS) -O3 -o $@ $< $(LDFLAGS) $(LDLIBS)

bin/filter_kernel2d_tbb: src/filter_kernel2d_tbb.cpp
	mkdir -p bin
	g++ $(CPPFLAGS) -O3 -o $@ $< $(LDFLAGS) $(LDLIBS) -ltbb

bin/filter_kernel2d_cuda_v1: src/filter_kernel2d_cuda_v1.cu
	mkdir -p bin
	nvcc -O3 --fmad=false -o $@ $<

bin/filter_kernel2d_cuda_v2: src/filter_kernel2d_cuda_v2.cu
	mkdir -p bin
	nvcc -O3 --fmad=false -o $@ $<
