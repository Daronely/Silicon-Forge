# Simulation model

All numbers are invented game units. No machine learning runs. The same settings always produce the same result.

A complete rig requires a matching board and CPU, fixed PCI, DDR, ATX and PWM slots, enough supply wattage and enough cooler capacity for summed heat. Switching sockets returns the CPU to inventory. Purchases persist. Eco and X scale advanced chip compute by 0.8 or 1.2 and power and heat by the square of that factor. Round to integers. Eco costs the fabrication quote and X adds $40.

Let t be 0 for prediction, 1 for text or 2 for images. Let s be the number of 10k record blocks, q the quality index from 0 to 2, m the model tier from 1 to 3 and e the epochs. Logarithms are natural.

- Work multiplier w = 1 + 0.25t. Rate r = 0.75 × compute + 0.5 × bandwidth.
- Memory in GB = 3m + s + t. Reject configurations above installed RAM.
- Simulation seconds d = ceil(65wsme / r). Each expansion adds 0.5 to the base clock multiplier. A repaired fan doubles throughput without changing billing.
- Charge ceil(d × watts / 400) for electricity and 12q for data when training starts.
- Accuracy = floor(55 + 6q + 5 ln(s+1) + 7 ln(m+1) + 18(1 − exp(−e/2.5)) − 2 max(0,e−2s−2) − t), capped at 99%. Extra epochs can hurt small datasets.
- Latency = ceil(850wm / r) ms. A sale requires both thresholds. Run profit subtracts energy and data from revenue. Equipment purchases separately reduce cash.

Every three deliveries raise rank k up to 4. Clients require at least 76 + 3k + t percent and at most 65 − 8k ms. Payout is $320 + $65t + $130k. Hardware purchases, expansions and failed runs preserve $75 for early contracts and $200 after six deliveries. Owned starter parts can be reinstalled for free.

## Workshop and hosting in 0.2

A custom CPU has 4, 8, 12 or 16 cores, clock 2.4, 3.2 or 4.0 GHz, process 14, 7 or 5 nm and socket A or B. The highest core count requires two sales. A 5 nm design requires an expansion. Design ownership is permanent per save.

- Compute equals cores × GHz × socket factor (1.2 for A, 1.5 for B).
- Watts equal 9 + cores × GHz² × process factor (0.92, 0.59 or 0.44). Heat equals 88% of rounded watts. Round each performance value to the nearest integer.
- Design costs $20. Fabrication costs $10 per core, $28 per clock step, $48 per process step and $32 extra for B.
- The second and third offers rotate the client and task. Each step adds $85, raises target accuracy by two points up to 91% and cuts allowed latency by 6 ms down to 27 ms. After three sales, the third offer pays another $480 and sets targets of 96% and 39 ms. A large model with 30k curated examples, eight epochs and the advanced rig can meet these.
- Each installed rack adds two slots. Servers cost $250. Every 20 seconds of active play, each server assigned to hosting at payout pays $12 net. Training servers add 0.75 to the clock multiplier each. Cooling does not affect hosting payouts.

## Home progression in 0.4

The starting budget is $750. The reserve includes unpurchased essentials in addition to the existing training buffer. Orders charge immediately. The $440 starter order groups three individually timed purchases. Picking up delivered equipment leaves it boxed until a valid placement click starts installation. Cancelling or reloading while carrying it preserves the purchase. The desk has nine positions. PC and monitor positions are relative to the desk. Room extensions start construction immediately. Building and shipping run in parallel. A reload credits elapsed wall time up to 60 seconds, longer than any individual timer. No automatic installation follows a delivery.

| Equipment | Cost | Delivery seconds | Build seconds |
| --- | ---: | ---: | ---: |
| Desk | 80 | 4 | 6 |
| PC with six starter components | 260 | 8 | 9 |
| Monitor | 100 | 5 | 4 |
| Wi-Fi | 85 | 6 | 4 |
| First extension | 200 | 0 | 14 |
| Rack A | 145 | 8 | 7 |
| Pro PC | 185 | 9 | 8 |
| Second extension | 320 | 0 | 18 |
| Rack B | 210 | 10 | 9 |

The Pro upgrade installs 24 GB RAM, adds 0.5 to training speed and unlocks desktop apps. Rooms increase the multiplier as before. Each rack requires a room and router. A shared LAN link and WAN link enable hosting. Rack B is on the same network.

Database jobs build an in-memory hash index over deterministic order batches of 512–2048 rows. A matching bucket pays $15 plus $10 per connected rack. Successful jobs have an eight-second cooldown. The row counts describe lookup work after index construction. They are fictional workloads.

## Campaign in 0.5

The 24 persistent objective bits are grouped in chapters of 4, 5, 5, 6 and 4. Story contracts are taken from Missions. Ordinary inbox jobs remain available. Physical upgrades can satisfy later checks ahead of time. Old slots with sales retain shop access. The workshop opens after desk, kit and display assembly. Completing two sales plus a PC upgrade unlocks the parts store. Finishing chapters two through four pays $150, $300 and $500 respectively. Sandbox keeps the winning slot.

After the introductory order, difficulty scales the run time by 0.65, 1 or 1.45. Heavy contracts also multiply time by 270 divided by compute, clamped to 1.25–5. Energy and data are billed up front using the base duration. The Pro chart shows projected accuracy and completed epochs. An early stop uses the most recent completed even epoch without a refund.

A run of 20 seconds or more can suffer a fan fault at 25% progress. Normal difficulty tests for heat above 80% or power above 85% of capacity. Expert triggers on every long run. Easy avoids the fault. A fault reduces throughput to 45%. Routing all six fan contacts gives 2× base throughput for the rest of the run. With no training underway and cash under the reserve plus $100, the mission log offers a separate $45 repair task.

The final benchmark needs an installed 16-core custom CPU, two or more training servers, a large model, 97% accuracy and at most 29 ms latency. See tests/campaign.gd for one complete feasible route.

## Campaign economy in 0.6

The opening pair comprises Nika and a second sale on a Pro machine with 24 GB. Later story chapters each permit one regular inbox delivery in addition to story contracts. Accepting, cancelling and failing a run do not consume the slot. Only a paid sale does. The chapter bitmask is stored as story.commissions. Saves without it keep previous progress and receive the current later chapter’s allowance. Old pending runs with insufficient hardware are reset and their recorded cost restored on migration. Persistent story checks use the installed parts.

The cumulative paid index allowance rises by three per chapter. Hosting income has a cumulative ceiling of $240 times the chapter number. Both limits disappear in Sandbox. Once the first model is sold a $45 recovery task is available below reserve plus $350, enough for an upgrade. Cash itself is never confiscated.

| Story task | Minimum compute | RAM in GB |
| --- | ---: | ---: |
| Nika | 44 | 8 |
| Relay | 60 | 24 |
| Vela vision and overfitting | 96 | 24 |
| Vela contract | 115 | 24 |
| Efficiency | 80 | 24 |
| Enterprise | 135 | 24 |
| Final | 145 | 24 |

Relay and the final test require three stable 1.6-second load stages at 62%, 78% and 94% of installed compute. Fan speed raises heat dissipation and consumes power. An unstable reading resets only the current hold. Opening the quick menu pauses the test. See scripts/bench.gd for the simulation.
