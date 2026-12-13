use std::fmt::Write;
fn main() {
    let mut total = 0;
    for _ in 0..5 {
        let mut s = String::new();
        for i in 0..1000000 { s.push_str(&i.to_string()); s.push(','); }
        total += s.len();
    }
    let mut out = String::new();
    write!(out, "{}", total).unwrap();
    println!("{}", out);
}
