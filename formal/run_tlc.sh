#!/usr/bin/env bash
# Runs the TLA+ checks for the zero-trust Raft model.
# Usage: bash run_tlc.sh [guard_only|guard_off|reach|guard_on|all]
# guard_on has a very large state space; "all" skips it. Run it separately and let it run long.
set -u
cd "$(dirname "$0")"
command -v java >/dev/null || { echo "Java is required (sudo apt install default-jre)"; exit 1; }
if [ ! -f tla2tools.jar ]; then
  echo "Downloading tla2tools.jar ..."
  curl -sSL -o tla2tools.jar https://github.com/tlaplus/tlaplus/releases/latest/download/tla2tools.jar || exit 1
fi
run() {
  echo "=== $1"
  java -XX:+UseParallelGC -cp tla2tools.jar tlc2.TLC -workers auto -config "$1.cfg" raft_zt.tla 2>&1 \
    | grep -E "^Error: Invariant|Model checking completed|No error has been found|states generated, |depth of the complete"
}
case "${1:-all}" in
  all) for c in guard_only guard_off reach; do run $c; done ;;
  *)   run "$1" ;;
esac
