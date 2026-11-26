Policy decision latency in microseconds (10 repeats of 20,000 calls each; Python 3.12.3 on x86_64).

| Function | Scenario | Mean | Median | SD | p95 | p99 | Max |
|---|---|---|---|---|---|---|---|
| decide() | Allow: core to core (policy 1) | 135.5 | 91.1 | 147.5 | 322.8 | 619.9 | 17566.4 |
| decide() | Allow: node004 inside window (12:00) | 156.9 | 106.2 | 143.6 | 371.7 | 692.4 | 12450.2 |
| decide() | Deny: external range (default deny) | 123.4 | 88.4 | 116.6 | 271.2 | 546.9 | 12748.6 |
| decide() | Deny: node004 at 22:00 (policy 2) | 149.8 | 107.4 | 125.1 | 341.5 | 619.5 | 10372.6 |
| decide() | Deny: 3 strikes (policy 3) | 130.9 | 92.0 | 122.3 | 296.0 | 575.0 | 11675.3 |
| guard.evaluate() | Allow: core message through the guard | 132.2 | 93.4 | 134.5 | 296.3 | 573.7 | 16675.0 |
