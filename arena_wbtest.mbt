///|
test "order sizes are deterministic and in range" {
  for i in 0..<30 {
    let size = order_size(42, i)
    assert_true(size >= 1 && size <= 4)
    assert_eq(size, order_size(42, i))
  }
}

///|
test "lowest valid bid wins, tie goes to seat A" {
  assert_eq(round_winner(10, 12, 2, 24, 24), 1)
  assert_eq(round_winner(12, 10, 2, 24, 24), 2)
  assert_eq(round_winner(10, 10, 2, 24, 24), 1)
}

///|
test "invalid bids cannot win" {
  // Below carrying cost (2 units * 3 = 6).
  assert_eq(round_winner(5, 9, 2, 24, 24), 2)
  // No capacity left.
  assert_eq(round_winner(9, 10, 2, 1, 24), 2)
  // Neither bid is valid.
  assert_eq(round_winner(0, 0, 2, 24, 24), 0)
}

///|
test "profit is bid minus carrying cost" {
  assert_eq(profit(10, 2), 4)
  assert_eq(profit(6, 2), 0)
}

///|
test "same strategies draw a seat-swapped match" {
  assert_eq(play_match(42, 2, 2), 0)
  assert_eq(play_match(7, 1, 1), 0)
}

///|
test "match and replay hash are deterministic" {
  assert_eq(play_match(42, 1, 3), play_match(42, 1, 3))
  assert_eq(replay_hash(42, 1, 3), replay_hash(42, 1, 3))
  assert_true(replay_hash(42, 1, 3) != replay_hash(43, 1, 3))
}

///|
test "round robin points are within bounds" {
  let margins = [0, 1, 2, 3, 5]
  for i in 0..<margins.length() {
    let points = round_robin_points(42, margins, i)
    assert_true(points >= 0 && points <= 8)
  }
}
