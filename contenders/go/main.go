package main

import (
	"fmt"
	"sync/atomic"
	"time"
)

var (
	m     map[string]int
	words = [6]string{
		"hi",
		"salute",
		"hola",
		"free mario",
		"GO KEN GOOOOOOOOOOOOOOO",
		"neva eva will i change on my fellas",
	}
	iterations uint64 
	trash      uint64
	started    atomic.Bool
)

func runnn() {
	key := 0
	started.Store(true)
	for {
		key = (key + 1) % len(words)
		trash += uint64(m[words[key]])
		iterations++
	}
}

func main() {
	m = make(map[string]int)
	for i := 0; i < len(words); i++ {
		m[words[i]] = i
	}

	go runnn()

	for !started.Load() {
		// spin wait
	}

	time.Sleep(1 * time.Second)
	results := iterations
	
	results += trash;
	results -= trash;

	fmt.Println(results)
}
