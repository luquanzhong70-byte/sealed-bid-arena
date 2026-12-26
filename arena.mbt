///|
/// Sealed-bid duel arena engine.
///
/// Two bots bid on 30 delivery orders. Each leg, a bot can carry at
/// most 24 units in total and pays a cost of 3 per unit carried.
/// The lowest valid bid wins an order; ties go to seat A. A match is
/// two legs with seats swapped, so neither bot keeps the tie-break
/// advantage for the whole match. Everything is deterministic: the
/// same seed and the same two strategies always produce the same
/// score and the same replay hash, which makes a match log easy to
/// verify or dispute.

///|
/// Number of orders in one leg.
pub fn orders_per_leg() -> Int {
  30
}

///|
/// Carrying capacity of one bot in one leg.
pub fn leg_capacity() -> Int {
  24
}

///|
/// Cost paid per unit carried.
pub fn unit_cost() -> Int {
  3
}

///|
/// One step of a small deterministic generator (LCG). The state is
/// kept in a fixed range so results do not depend on overflow.
pub fn lcg_next(state : Int) -> Int {
  // Small modulus/multiplier: the product stays well inside Int range,
  // so results never depend on overflow behaviour.
  let x = state % 9973
  let y = if x < 0 { x + 9973 } else { x }
  (y * 9301 + 49297) % 9973
}

///|
/// Size (1..4 units) of the order at `index` for a given seed.
pub fn order_size(seed : Int, index : Int) -> Int {
  let mut state = seed + 7
  for _ in 0..<=index {
    state = lcg_next(state)
  }
  state % 4 + 1
}

///|
/// A bid is valid when it at least covers the carrying cost and the
/// bot still has room for the order.
pub fn valid_bid(bid : Int, size : Int, capacity_left : Int) -> Bool {
  bid >= size * unit_cost() && size <= capacity_left
}

///|
/// Winner of one order: 0 = nobody, 1 = seat A, 2 = seat B.
/// Lowest valid bid wins; an exact tie goes to seat A.
pub fn round_winner(
  bid_a : Int,
  bid_b : Int,
  size : Int,
  capacity_a : Int,
  capacity_b : Int,
) -> Int {
  let a_ok = valid_bid(bid_a, size, capacity_a)
  let b_ok = valid_bid(bid_b, size, capacity_b)
  if a_ok && b_ok {
    if bid_a <= bid_b { 1 } else { 2 }
  } else if a_ok {
    1
  } else if b_ok {
    2
  } else {
    0
  }
}

///|
/// Profit kept by the winner of an order.
pub fn profit(bid : Int, size : Int) -> Int {
  bid - size * unit_cost()
}

///|
/// Bid of a simple strategy: cost plus a fixed margin per unit.
/// A smaller margin wins more orders but keeps less profit each time.
/// A bot with no room left passes by bidding 0 (invalid).
pub fn strategy_bid(margin : Int, size : Int, capacity_left : Int) -> Int {
  if size > capacity_left {
    0
  } else {
    size * unit_cost() + margin * size
  }
}

///|
/// Play one leg. `margin_seat_a` / `margin_seat_b` describe the two
/// strategies. Returns seat A's profit minus seat B's profit.
pub fn play_leg(seed : Int, margin_seat_a : Int, margin_seat_b : Int) -> Int {
  let mut capacity_a = leg_capacity()
  let mut capacity_b = leg_capacity()
  let mut score = 0
  for i in 0..<orders_per_leg() {
    let size = order_size(seed, i)
    let bid_a = strategy_bid(margin_seat_a, size, capacity_a)
    let bid_b = strategy_bid(margin_seat_b, size, capacity_b)
    let winner = round_winner(bid_a, bid_b, size, capacity_a, capacity_b)
    if winner == 1 {
      capacity_a = capacity_a - size
      score = score + profit(bid_a, size)
    } else if winner == 2 {
      capacity_b = capacity_b - size
      score = score - profit(bid_b, size)
    }
  }
  score
}

///|
/// Play a full match: two legs over the same order stream with seats
/// swapped, so the seat-A tie-break advantage cancels exactly and
/// identical strategies always draw. Returns bot 1's total profit
/// minus bot 2's total profit, so a positive value means bot 1 won.
pub fn play_match(seed : Int, margin_bot1 : Int, margin_bot2 : Int) -> Int {
  let leg1 = play_leg(seed, margin_bot1, margin_bot2)
  let leg2 = play_leg(seed, margin_bot2, margin_bot1)
  leg1 - leg2
}

///|
/// Deterministic replay hash of a match. Re-running the same seed
/// and strategies must reproduce this value; a tampered log will not.
pub fn replay_hash(seed : Int, margin_bot1 : Int, margin_bot2 : Int) -> Int {
  let mut hash = 17
  for leg in 0..<2 {
    let leg_seed = seed
    let margin_a = if leg == 0 { margin_bot1 } else { margin_bot2 }
    let margin_b = if leg == 0 { margin_bot2 } else { margin_bot1 }
    let mut capacity_a = leg_capacity()
    let mut capacity_b = leg_capacity()
    for i in 0..<orders_per_leg() {
      let size = order_size(leg_seed, i)
      let bid_a = strategy_bid(margin_a, size, capacity_a)
      let bid_b = strategy_bid(margin_b, size, capacity_b)
      let winner = round_winner(bid_a, bid_b, size, capacity_a, capacity_b)
      if winner == 1 {
        capacity_a = capacity_a - size
      } else if winner == 2 {
        capacity_b = capacity_b - size
      }
      hash = (hash * 31 + size * 100 + winner * 10 + bid_a + bid_b) % 1000000007
    }
  }
  hash
}

///|
/// Round-robin points for a field of margin strategies: each pair
/// plays one match, a win is worth 2 points and a draw 1 point.
/// Returns the points of the strategy at `index`.
pub fn round_robin_points(seed : Int, margins : Array[Int], index : Int) -> Int {
  let mut points = 0
  for j in 0..<margins.length() {
    if j != index {
      let diff = play_match(seed + index * 100 + j, margins[index], margins[j])
      if diff > 0 {
        points = points + 2
      } else if diff == 0 {
        points = points + 1
      }
    }
  }
  points
}
