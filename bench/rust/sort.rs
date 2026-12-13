fn main() {
    let n = 2000000usize;
    let mut v: Vec<i64> = Vec::with_capacity(0);
    let mut x = 1i64;
    for _ in 0..n { x = (x * 1103515245 + 12345) % 2147483648; v.push(x); }
    v.sort();
    let mut check = 0;
    for i in 0..1000 { check += v[i * 1000] % 1000; }
    println!("{} {}", check, v[0] <= v[n - 1]);
}
