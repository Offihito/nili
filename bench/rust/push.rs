fn main() {
    let mut total = 0i64;
    for _ in 0..10 {
        let mut v: Vec<i64> = Vec::new();
        for i in 0..5000000i64 { v.push(std::hint::black_box(i)); }
        total += v.len() as i64 + v[v.len() - 1];
    }
    println!("{}", total);
}
