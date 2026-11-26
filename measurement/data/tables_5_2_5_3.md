## Table 5.2 Propagation latency (ms)
| Metric | n | Mean | Median | SD | Min | p95 | Max |
|---|---|---|---|---|---|---|---|
| Detection (trigger to node001 file) | 28 | 10.6 | 10.4 | 6.4 | 2.0 | 23.6 | 27.9 |
| Notice to node002 (file, vs node001) | 28 | 6.2 | 5.6 | 6.3 | -5.5 | 15.4 | 20.6 |
| Notice to node003 (file, vs node001) | 28 | 5.2 | 3.7 | 8.2 | -12.3 | 19.3 | 21.0 |
| Notice to router0 (file, vs node001) | 28 | 7.0 | 7.0 | 8.9 | -12.2 | 21.7 | 23.0 |
| Enforcement lag node001 route | 28 | 1186.8 | 1182.7 | 531.6 | 356.0 | 1925.7 | 1948.7 |
| Enforcement lag node001 zt | 28 | 1191.1 | 1189.2 | 532.6 | 356.0 | 1940.7 | 1948.7 |
| Enforcement lag node002 route | 28 | 1208.5 | 1187.8 | 533.5 | 339.3 | 1913.2 | 1957.8 |
| Enforcement lag node002 zt | 28 | 1213.6 | 1187.8 | 532.9 | 339.3 | 1913.2 | 1957.8 |
| Enforcement lag node003 route | 28 | 1214.1 | 1189.6 | 523.6 | 367.5 | 1917.4 | 1958.2 |
| Enforcement lag node003 zt | 28 | 1219.4 | 1203.3 | 523.0 | 379.2 | 1929.6 | 1958.2 |
| Enforcement lag router0 zt | 28 | 541.2 | 643.1 | 285.7 | 67.3 | 920.4 | 926.1 |
| End-to-end isolation node001 | 28 | 1201.7 | 1196.0 | 530.0 | 370.2 | 1946.9 | 1953.0 |
| End-to-end isolation node002 | 28 | 1230.3 | 1208.4 | 530.2 | 366.7 | 1930.9 | 1967.5 |
| End-to-end isolation node003 | 28 | 1235.3 | 1225.9 | 521.3 | 397.1 | 1948.0 | 1980.4 |
| End-to-end isolation router0 | 28 | 558.8 | 659.4 | 283.7 | 81.9 | 925.1 | 935.4 |

## Table 5.3 Revocation latency (ms, from local release call)
| Metric | n | Mean | Median | SD | Min | p95 | Max |
|---|---|---|---|---|---|---|---|
| node001 file | 28 | 0.6 | 0.6 | 0.2 | 0.4 | 0.8 | 1.3 |
| node001 route | 28 | 983.3 | 990.7 | 606.8 | 55.6 | 1801.9 | 1910.2 |
| node001 zt | 28 | 989.0 | 990.7 | 605.9 | 55.6 | 1801.9 | 1910.2 |
| node002 file | 28 | 0.6 | 0.6 | 0.2 | 0.4 | 1.0 | 1.1 |
| node002 route | 28 | 1012.8 | 995.0 | 617.6 | 43.9 | 1816.4 | 1902.5 |
| node002 zt | 28 | 1021.7 | 995.0 | 619.9 | 61.2 | 1825.0 | 1912.6 |
| node003 file | 28 | 0.6 | 0.6 | 0.2 | 0.4 | 0.9 | 1.3 |
| node003 route | 28 | 1023.8 | 1012.8 | 613.1 | 66.7 | 1828.6 | 1921.0 |
| node003 zt | 28 | 1035.5 | 1032.5 | 615.0 | 66.7 | 1845.4 | 1932.3 |
| router0 file | 28 | 0.4 | 0.4 | 0.1 | 0.3 | 0.7 | 0.7 |
| router0 zt | 28 | 508.6 | 545.3 | 255.4 | 34.7 | 875.5 | 1005.0 |
