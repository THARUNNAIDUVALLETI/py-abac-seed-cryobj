#!/usr/bin/env python3
"""Host-side orchestrator. usage: python3 run_trials.py [trials=30] [outdir=results] [attacker=node004]"""
import subprocess, sys, json, time, os, random

TRIALS = int(sys.argv[1]) if len(sys.argv) > 1 else 30
OUT = sys.argv[2] if len(sys.argv) > 2 else "results"
ATT = sys.argv[3] if len(sys.argv) > 3 else "node004"
IPS = {"node001": "10.166.0.72", "node002": "10.166.0.73", "node003": "10.166.0.74", "node004": "10.166.0.75"}
WATCH = ["node001", "node002", "node003", "router0"]
HERE = os.path.dirname(os.path.abspath(__file__))

def sh(c):
    return subprocess.run(c, capture_output=True, text=True)

def find(name):
    names = sh(["docker", "ps", "--format", "{{.Names}}"]).stdout.split()
    hit = [n for n in names if name in n]
    if len(hit) != 1:
        sys.exit(f"cannot uniquely match container for '{name}': {hit}")
    return hit[0]

def dx(c, cmd):
    return sh(["docker", "exec", c] + cmd)

def role(n):
    return "ZT_ROLE=" + ("router" if n.startswith("router") else "node")

def main():
    os.makedirs(OUT, exist_ok=True)
    C = {n: find(n) for n in set(WATCH + [ATT])}
    ip = IPS[ATT]
    for n in WATCH:
        sh(["docker", "cp", os.path.join(HERE, "zt_watch.py"), f"{C[n]}:/app/zt_watch.py"])
    for i in range(1, TRIALS + 1):
        for n in WATCH:
            dx(C[n], ["python3", "-c", f"import sys;sys.path.insert(0,'/app');import zt_common as z;z.release('{ip}')"])
        time.sleep(6)
        procs = {n: subprocess.Popen(["docker", "exec", "-e", role(n), C[n], "python3", "/app/zt_watch.py",
                 "appear", ip, f"/tmp/appear_{i}.json", "30"]) for n in WATCH}
        time.sleep(1.5 + random.uniform(0, 2.0))
        trig = dx(C[ATT], ["python3", "-c",
            "import socket,time\ns=socket.socket();s.settimeout(3)\nt=time.time_ns();print(t,flush=True)\n"
            f"try: s.connect(('{IPS['node001']}',9999))\nexcept Exception: pass"])
        try:
            t_trig = int(trig.stdout.split()[0])
        except Exception:
            print("trigger failed", trig.stderr)
            for p in procs.values(): p.kill()
            continue
        for p in procs.values():
            p.wait()
        prop = {"trial": i, "t_trigger": t_trig, "nodes": {}}
        for n in WATCH:
            r = dx(C[n], ["cat", f"/tmp/appear_{i}.json"])
            prop["nodes"][n] = json.loads(r.stdout) if r.stdout else None
        json.dump(prop, open(f"{OUT}/propagation_{i}.json", "w"))
        T = time.time_ns() + int((3 + random.uniform(0, 2.0)) * 1e9)
        procs = {n: subprocess.Popen(["docker", "exec", "-e", role(n), C[n], "python3", "/app/zt_watch.py",
                 "vanish", ip, f"/tmp/vanish_{i}.json", "30", str(T)]) for n in WATCH}
        for p in procs.values():
            p.wait()
        rev = {"trial": i, "T": T, "nodes": {}}
        for n in WATCH:
            r = dx(C[n], ["cat", f"/tmp/vanish_{i}.json"])
            rev["nodes"][n] = json.loads(r.stdout) if r.stdout else None
        json.dump(rev, open(f"{OUT}/revocation_{i}.json", "w"))
        print(f"trial {i}/{TRIALS} done")
        time.sleep(4)

main()
