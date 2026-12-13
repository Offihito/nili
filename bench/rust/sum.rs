fn main() {
    let n = 10000000i64;
    let mut v: Vec<i64> = Vec::new();
    for i in 0..n { v.push(i % 1000); }
    let mut total = 0i64;
    for _ in 0..20 { for i in 0..v.len() { total += v[i]; } }
    println!("{}", total);
}
