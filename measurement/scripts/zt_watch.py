#!/usr/bin/env python3
"""In-container watcher: usage zt_watch.py <appear|vanish> <ip> <out.json> [timeout_s] [start_at_ns]"""
import sys, os, json, time, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, "/app")
import zt_common as zt

def blackholes():
    out = set()
    try:
        r = subprocess.run(["ip", "route", "show", "type", "blackhole"], capture_output=True, text=True)
    except FileNotFoundError:
        return out
    for line in r.stdout.splitlines():
        p = line.split()
        if len(p) >= 2 and p[0] == "blackhole":
            out.add(p[1].split("/")[0])
    return out

def state(ip):
    return {"file": ip in zt.quarantined(), "route": ip in blackholes(),
            "zt": ip in zt.ipt_drop_set("ZT")}

def main():
    mode, ip, out = sys.argv[1], sys.argv[2], sys.argv[3]
    timeout = float(sys.argv[4]) if len(sys.argv) > 4 else 30.0
    start_ns = int(sys.argv[5]) if len(sys.argv) > 5 else 0
    want = (mode == "appear")
    res = {"mode": mode, "ip": ip, "host": os.uname().nodename, "t": {}}
    res["initial_state"] = state(ip)
    track = {k for k, v in res["initial_state"].items() if v} if mode == "vanish" else None
    res["pre_present"] = mode == "appear" and any(res["initial_state"].values())
    if mode == "vanish" and start_ns:
        while time.time_ns() < start_ns:
            time.sleep(0.0005)
        res["t_release"] = time.time_ns()
        zt.release(ip)
    end = time.time() + timeout
    router = os.environ.get("ZT_ROLE") == "router"
    def done():
        t = res["t"]
        if track is not None:
            return track <= set(t)
        if router:
            return "file" in t and ("zt" in t or "ztext" in t)
        return {"file", "route", "zt"} <= set(t)
    while time.time() < end and not done():
        t0 = time.time_ns()
        st = state(ip)
        for k, v in st.items():
            if k not in res["t"] and v == want and (track is None or k in track):
                res["t"][k] = t0
        time.sleep(0.002)
    res["complete"] = done()
    res["final_state"] = state(ip)
    json.dump(res, open(out, "w"))

if __name__ == "__main__":
    main()
