CXX = g++
CXXFLAGS = -O3 -march=native -flto -fomit-frame-pointer -fno-plt -Wall -std=c++17

all: sender receiver

sender: sender.cpp
	$(CXX) $(CXXFLAGS) -o sender sender.cpp

receiver: receiver.cpp
	$(CXX) $(CXXFLAGS) -o receiver receiver.cpp

clean:
	rm -f sender receiver