#!/usr/bin/env python3
"""usage: python3 summarise.py [resultsdir=results]  -> tables_5_2_5_3.md (ms)"""
import json, glob, sys, statistics as st
D = sys.argv[1] if len(sys.argv) > 1 else "results"
def stats(v):
    if not v: return ["n/a"] * 7
    v = sorted(v)
    p95 = v[min(len(v) - 1, int(round(0.95 * (len(v) - 1))))]
    return [len(v), f"{st.mean(v):.1f}", f"{st.median(v):.1f}",
            f"{st.stdev(v) if len(v) > 1 else 0:.1f}", f"{v[0]:.1f}", f"{p95:.1f}", f"{v[-1]:.1f}"]
def row(label, v): return "| " + " | ".join(map(str, [label] + stats(v))) + " |"
hdr = "| Metric | n | Mean | Median | SD | Min | p95 | Max |\n|---|---|---|---|---|---|---|---|"
ms = lambda a, b: (a - b) / 1e6
det, prop, enf, e2e = [], {}, {}, {}
for f in sorted(glob.glob(f"{D}/propagation_*.json")):
    d = json.load(open(f)); N = d["nodes"]; t0 = d["t_trigger"]
    n1 = N.get("node001")
    if not n1 or "file" not in n1["t"]: continue
    tq1 = n1["t"]["file"]; det.append(ms(tq1, t0))
    for n, r in N.items():
        if not r: continue
        t = r["t"]
        if n != "node001" and "file" in t: prop.setdefault(n, []).append(ms(t["file"], tq1))
        if "file" in t:
            for k in ("route", "zt", "ztext"):
                if k in t: enf.setdefault(f"{n} {k}", []).append(ms(t[k], t["file"]))
        done = [t[k] for k in ("file", "route", "zt", "ztext") if k in t]
        if r.get("complete") and done:
            e2e.setdefault(n, []).append(ms(max(done), t0))
rev = {}
for f in sorted(glob.glob(f"{D}/revocation_*.json")):
    d = json.load(open(f))
    for n, r in d["nodes"].items():
        if not r or "t_release" not in r: continue
        for k, t in r["t"].items():
            rev.setdefault(f"{n} {k}", []).append(ms(t, r["t_release"]))
o = ["## Table 5.2 Propagation latency (ms)", hdr, row("Detection (trigger to node001 file)", det)]
o += [row(f"Notice to {n} (file, vs node001)", v) for n, v in sorted(prop.items())]
o += [row(f"Enforcement lag {k}", v) for k, v in sorted(enf.items())]
o += [row(f"End-to-end isolation {n}", v) for n, v in sorted(e2e.items())]
o += ["", "## Table 5.3 Revocation latency (ms, from local release call)", hdr]
o += [row(k, v) for k, v in sorted(rev.items())]
open("tables_5_2_5_3.md", "w").write("\n".join(o) + "\n"); print("\n".join(o))
