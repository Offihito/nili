fn main() {
    let n = 300usize;
    let mut a = Vec::new(); let mut b = Vec::new(); let mut c = Vec::new();
    for i in 0..n * n { a.push((i % 7) as f64 * 0.5); b.push((i % 11) as f64 * 0.25); c.push(0.0f64); }
    for _ in 0..5 {
        for i in 0..n { for k in 0..n { let aik = a[i * n + k]; for j in 0..n { c[i * n + j] += aik * b[k * n + j]; } } }
    }
    let t: f64 = c.iter().sum();
    println!("{:.1}", t);
}
