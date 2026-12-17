# Simulation model

All numbers are invented game units. No machine learning runs. The same settings always produce the same result.

A complete rig requires a matching board and CPU, fixed PCI, DDR, ATX and PWM slots, enough supply wattage and enough cooler capacity for summed heat. Switching sockets returns the CPU to inventory. Purchases persist. Eco and X scale advanced chip compute by 0.8 or 1.2 and power and heat by the square of that factor. Round to integers. Eco costs the fabrication quote and X adds $40.

Let t be 0 for prediction, 1 for text or 2 for images. Let s be the number of 10k record blocks, q the quality index from 0 to 2, m the model tier from 1 to 3 and e the epochs. Logarithms are natural.

- Work multiplier w = 1 + 0.25t. Rate r = 0.75 × compute + 0.5 × bandwidth.
- Memory in GB = 3m + s + t. Reject configurations above installed RAM.
- Simulation seconds d = ceil(65wsme / r). Each expansion adds 0.5 to the base clock multiplier. Fast forward multiplies that clock without changing billing.
- Charge ceil(d × watts / 400) for electricity and 12q for data when training starts.
- Accuracy = floor(55 + 6q + 5 ln(s+1) + 7 ln(m+1) + 18(1 − exp(−e/2.5)) − 2 max(0,e−2s−2) − t), capped at 99%. Extra epochs can hurt small datasets.
- Latency = ceil(850wm / r) ms. A sale requires both thresholds. Run profit subtracts energy and data from revenue. Equipment purchases separately reduce cash.

Every three deliveries raise rank k up to 4. Clients require at least 76 + 3k + t percent and at most 65 − 8k ms. Payout is $320 + $65t + $130k. Hardware purchases, expansions and failed runs preserve $50 for early contracts and $200 after six deliveries. Owned starter parts can be reinstalled for free.
