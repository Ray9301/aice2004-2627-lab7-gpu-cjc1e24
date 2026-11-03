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

