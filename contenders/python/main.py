import threading
import time

map = {}
words = [
    "hi",
    "salute",
    "hola",
    "free mario",
    "GO KEN GOOOOOOOOOOOOOOO",
    "neva eva will i change on my fellas",
]

iterations = 0 
trash = int(0)
key = 0
started = threading.Event()

def runnn():
    global iterations, trash, key
    started.set()
    while True:
        key = (key + 1) % len(words)
        trash += map[words[key]]
        iterations += 1

def main():
    global map
    for i, word in enumerate(words):
        map[word] = i

    thread = threading.Thread(target=runnn)
    thread.daemon = True
    thread.start()

    _ = started.wait()

    time.sleep(1)

    results = iterations
    print(results)

if __name__ == "__main__":
    main()

