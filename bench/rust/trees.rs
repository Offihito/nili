struct Node { left: Option<Box<Node>>, right: Option<Box<Node>> }
fn make(d: i32) -> Node {
    if d == 0 { return Node { left: None, right: None }; }
    Node { left: Some(Box::new(make(d - 1))), right: Some(Box::new(make(d - 1))) }
}
fn check(n: &Node) -> i64 {
    match (&n.left, &n.right) { (Some(l), Some(r)) => 1 + check(l) + check(r), _ => 1 }
}
fn main() {
    let max = 18;
    let ll = make(max);
    let mut total = 0;
    let mut d = 4;
    while d <= max {
        let it = 1i64 << (max - d + 4);
        for _ in 0..it { let t = make(d); total += check(&t); }
        d += 2;
    }
    println!("{} {}", total, check(&ll));
}
