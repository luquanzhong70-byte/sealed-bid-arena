# Sealed-Bid Arena (MoonBit)

A deterministic sealed-bid duel arena engine written in MoonBit, built for
the MoonBit Hackathon 2026 (December round).

## The game

- Two bots bid on **30 delivery orders** per leg.
- Each bot can carry at most **24 units** per leg and pays a cost of
  **3 per unit** carried.
- The **lowest valid bid** wins an order; a bid must at least cover the
  carrying cost and fit in the remaining capacity. Exact ties go to seat A.
- A match is **two legs with seats swapped**, so neither bot keeps the
  tie-break advantage for the whole match.
- Everything is deterministic: the same seed and strategies always produce
  the same score and the same `replay_hash`, so a match log can be verified
  or disputed by re-running it.

## Why MoonBit

The engine is a pure, allocation-light core with no I/O, which fits
MoonBit's fast compile times and Wasm/native targets. The same code can run
as a CLI demo today and be embedded in a browser arena later without
changing the rules.

## Run it

```bash
moon run cmd/main   # round-robin league of margin strategies
moon test           # deterministic rules / replay tests
moon check          # type check
```

Example output:

```text
Sealed-bid arena: 30 orders/leg, capacity 24, cost 3/unit
margin 0: 0 points
margin 1: 2 points
margin 2: 4 points
margin 3: 6 points
margin 5: 8 points
exhibition margin1 vs margin3: diff=-96 replay_hash=...
```

A counter-intuitive finding from the demo league: bidding *higher* wins.
A low-margin bot wins the early orders, fills its 24-unit capacity, and
then has to pass, while the high-margin bot takes the remaining orders
uncontested at a fat margin. Capacity pacing, not just price, decides
the match — that is the strategy space this engine is built to explore.

## Layout

- `arena.mbt` — the engine: order generation, bid validity, winner rules,
  leg/match simulation, replay hash, round-robin points.
- `arena_wbtest.mbt` — tests for determinism, tie-breaks, invalid bids,
  seat-swapped draws and replay hashes.
- `cmd/main/main.mbt` — runnable demo league.

## Roadmap

- More strategy families (capacity-aware pacing, endgame dumping).
- JSON match-log export/import with hash verification.
- Browser arena compiled from the same MoonBit core.

## License

MIT
