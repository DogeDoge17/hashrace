const map = new Map();
const words = [
    "hi",
    "salute",
    "hola",
    "free mario",
    "GO KEN GOOOOOOOOOOOOOOO",
    "neva eva will i change on my fellas",
];

let iterations = 0;
let trash = 0;
let key = 0;

for (let i = 0; i < words.length; i++) {
    map.set(words[i], i);
}

const runnn = () => {
    while (true) {
        key = (key + 1) % words.length;
        trash += map.get(words[key]);
        iterations++;
    }
};

const main = async () => {
    setImmediate(() => {
        const start = Date.now();
        while (Date.now() - start < 1000) {
            key = (key + 1) % words.length;
            trash += map.get(words[key]);
            iterations++;
        }
        console.log(iterations);
        process.exit(0);
    });
};

main();
