///|
/// Demo entry point: a small round-robin league of margin strategies.
/// Run with `moon run cmd/main` from the project root.
fn main {
  let margins = [0, 1, 2, 3, 5]
  println("Sealed-bid arena: 30 orders/leg, capacity 24, cost 3/unit")
  for i in 0..<margins.length() {
    let points = @lib.round_robin_points(42, margins, i)
    println("margin \{margins[i]}: \{points} points")
  }
  let diff = @lib.play_match(42, 1, 3)
  let hash = @lib.replay_hash(42, 1, 3)
  println("exhibition margin1 vs margin3: diff=\{diff} replay_hash=\{hash}")
}
