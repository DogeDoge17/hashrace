#include <atomic>
#include <cstdint>
#include <unordered_map>
#include <thread> 
#include <chrono>
#include <iostream>
#include <array>

std::unordered_map<std::string, int> map;

std::array<std::string, 6> words = {
  "hi",
  "salute",
  "hola",
  "free mario",
  "GO KEN GOOOOOOOOOOOOOOO",
  "neva eva will i change on my fellas",
};

volatile uint64_t iterations = 0; // purposefully not atomic
volatile uint64_t trash;

std::atomic<bool> started = false;

void runnn() {

  int key = 0;

  started = true;
  do {
    key = (key + 1) %  words.size(); 
    
    trash += map[words[key]];

    iterations++;
  } while(true);
}

int main() {

  for(int i = 0; i < words.size(); ++i) {
    map.insert({words[i], i}); 
  }
  

  std::thread thread(runnn);
  thread.detach();

  while(!started);

  std::this_thread::sleep_for(std::chrono::seconds(1));

  auto results = iterations;

  std::cout << results << std::endl;

  return 0;
}
