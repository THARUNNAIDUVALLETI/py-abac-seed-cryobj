#!/usr/bin/env python3
"""Policy decision latency benchmark (Table 5.1).
usage: python3 bench_decision.py [calls_per_repeat=20000] [repeats=10] [out_prefix=decision]
"""
import csv, math, os, platform, statistics, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, "/app")
import enforce_ip_policy as E
import raft_guard as G

N = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
R = int(sys.argv[2]) if len(sys.argv) > 2 else 10
PREFIX = sys.argv[3] if len(sys.argv) > 3 else "decision"
WARMUP = 2000

CASES = [
    ("Allow: core to core (policy 1)",        "10.166.0.72", "10.166.0.73", "raft_message",   12, 0, True),
    ("Allow: node004 inside window (12:00)",  "10.166.0.75", "10.166.0.72", "append_entries", 12, 0, True),
    ("Deny: external range (default deny)",   "10.166.0.72", "10.100.0.100", "raft_message",  12, 0, False),
    ("Deny: node004 at 22:00 (policy 2)",     "10.166.0.75", "10.166.0.72", "raft_message",   22, 0, False),
    ("Deny: 3 strikes (policy 3)",            "10.166.0.73", "10.166.0.72", "raft_message",   12, 3, False),
]

def pct(sorted_ns, p):
    k = max(0, math.ceil(p / 100 * len(sorted_ns)) - 1)
    return sorted_ns[k]

def stats(samples_ns):
    s = sorted(samples_ns)
    us = lambda v: v / 1000.0
    return {"n": len(s), "mean_us": us(statistics.fmean(s)), "median_us": us(statistics.median(s)),
            "sd_us": us(statistics.pstdev(s)), "p95_us": us(pct(s, 95)), "p99_us": us(pct(s, 99)),
            "min_us": us(s[0]), "max_us": us(s[-1])}

def bench(fn, expected):
    for _ in range(WARMUP):
        fn()
    all_ns, repeat_medians = [], []
    for _ in range(R):
        ns = []
        for _ in range(N):
            t0 = time.perf_counter_ns()
            out = fn()
            ns.append(time.perf_counter_ns() - t0)
            if out != expected:
                raise SystemExit(f"unexpected decision {out}, expected {expected}")
        all_ns += ns
        repeat_medians.append(statistics.median(ns) / 1000.0)
    st = stats(all_ns)
    st["repeat_median_sd_us"] = statistics.pstdev(repeat_medians)
    return st

def main():
    pdp = E.load_pdp()
    rows = []
    for label, s, d, a, h, k, exp in CASES:
        st = bench(lambda: E.decide(pdp, s, d, a, h, k), exp)
        rows.append(("decide()", label, st))
        print(f"decide  {label:42s} median {st['median_us']:.1f} us  p99 {st['p99_us']:.1f} us")

    class Fake:
        pass
    E.current_hour = lambda: 12
    clock = [1000.0]
    g = G.RaftGuard(Fake(), "leader", "node1", pdp=pdp, clock=lambda: clock[0])
    g.cert_status = lambda name: "valid"
    g.flood_limit = lambda: 10 ** 9
    msg = {"type": "append_entries", "term": 5}
    st = bench(lambda: g.evaluate("10.166.0.73", msg)[0], True)
    rows.append(("guard.evaluate()", "Allow: core message through the guard", st))
    print(f"guard   median {st['median_us']:.1f} us  p99 {st['p99_us']:.1f} us")

    with open(f"{PREFIX}_summary.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["function","scenario","calls","repeats","mean_us","median_us","sd_us","p95_us","p99_us","min_us","max_us","sd_of_repeat_medians_us"])
        for fn, label, st in rows:
            w.writerow([fn, label, st["n"], R, *(f"{st[k]:.2f}" for k in ("mean_us","median_us","sd_us","p95_us","p99_us","min_us","max_us","repeat_median_sd_us"))])
    with open(f"{PREFIX}_table.md", "w") as f:
        f.write(f"Policy decision latency in microseconds ({R} repeats of {N:,} calls each; Python {platform.python_version()} on {platform.machine()}).\n\n")
        f.write("| Function | Scenario | Mean | Median | SD | p95 | p99 | Max |\n|---|---|---|---|---|---|---|---|\n")
        for fn, label, st in rows:
            f.write(f"| {fn} | {label} | {st['mean_us']:.1f} | {st['median_us']:.1f} | {st['sd_us']:.1f} | {st['p95_us']:.1f} | {st['p99_us']:.1f} | {st['max_us']:.1f} |\n")
    print(f"written {PREFIX}_summary.csv and {PREFIX}_table.md")

if __name__ == "__main__":
    main()
