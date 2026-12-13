use std::collections::HashMap;
fn main() {
    let n = 2000000i64;
    let mut m: HashMap<i64, i64> = HashMap::new();
    let mut x = 1i64;
    for i in 0..n { x = (x * 1103515245 + 12345) % 2147483648; m.insert(x, i); }
    let mut found = 0;
    x = 1;
    for _ in 0..n { x = (x * 1103515245 + 12345) % 2147483648; if let Some(v) = m.get(&x) { found += v & 1; } }
    println!("{} {}", m.len(), found);
}
