CXX 	= g++
FLEX 	= flex
BISON  	= bison
CXXFLAGS= -Wall -std=c++17 -Isrc -Ibuild -MMD -MP
OBJS 	= build/main.o build/ast.o build/parser.o build/lexer.o 

all: build/qlangc

build/qlangc: $(OBJS)
	$(CXX) $^ -o $@ 

build/parser.cpp build/parser.hpp &: src/parser/parser.y
	@mkdir -p build
	$(BISON) -d -o build/parser.cpp $<

build/lexer.cpp: src/lexer/lexer.l
	@mkdir -p build
	$(FLEX) -o $@ $<

build/%.o: build/%.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/%.o: src/%.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/%.o: src/ast/%.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -c $< -o $@ 

build/lexer.o build/main.o: build/parser.hpp

-include $(OBJS:.o=.d)

clean:
	rm -rf build

.PHONY: all clean