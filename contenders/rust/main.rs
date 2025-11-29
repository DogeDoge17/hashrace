use std::collections::HashMap;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::Arc;
use std::thread;
use std::time::Duration;

static ITERATIONS: AtomicU64 = AtomicU64::new(0);
static TRASH: AtomicU64 = AtomicU64::new(0);

fn runnn(map: Arc<HashMap<String, usize>>, words: Arc<Vec<String>>, started: Arc<AtomicBool>) {
    let mut key = 0;
    started.store(true, Ordering::Relaxed);
    
    loop {
        key = (key + 1) % words.len();
        
        if let Some(&value) = map.get(&words[key]) {
            TRASH.fetch_add(value as u64, Ordering::Relaxed);
        }
        ITERATIONS.fetch_add(1, Ordering::Relaxed);
    }
}

fn main() {
    let words = vec![
        "hi".to_string(),
        "salute".to_string(),
        "hola".to_string(),
        "free mario".to_string(),
        "GO KEN GOOOOOOOOOOOOOOO".to_string(),
        "neva eva will i change on my fellas".to_string(),
    ];
    
    let mut map = HashMap::new();
    for (i, word) in words.iter().enumerate() {
        map.insert(word.clone(), i);
    }
    
    let map = Arc::new(map);
    let words = Arc::new(words);
    let started = Arc::new(AtomicBool::new(false));
    
    let map_clone = Arc::clone(&map);
    let words_clone = Arc::clone(&words);
    let started_clone = Arc::clone(&started);
    
    thread::spawn(move || {
        runnn(map_clone, words_clone, started_clone);
    });
    
    while !started.load(Ordering::Relaxed) {}
    thread::sleep(Duration::from_secs(1));
    
    let results = ITERATIONS.load(Ordering::Relaxed);
    println!("{}", results);
}
