# Measurement kit (report Section 5)

## Scripts (measurement/scripts)
- bench_decision.py: policy decision latency (Table 5.1). Run inside the node001 container.
  Example: python3 /app/bench_decision.py 20000 10 decision
- run_trials.py: runs the propagation and revocation trials against the live network.
  Example: python3 run_trials.py 30 results node004
- zt_watch.py: watcher that records when the quarantine record, route and firewall rule appear and disappear on a host.
- summarise.py: turns a results folder into tables_5_2_5_3.md (Tables 5.2 and 5.3).
  Example: python3 summarise.py results30c

## Data (measurement/data)
- decision_summary.csv, decision_table.md: Table 5.1 (10 repeats of 20,000 calls per case).
- results30c: the 30-trial run behind Tables 5.2 and 5.3. Trial 24 is excluded from the
  propagation tables because of a stall in the test harness (29 trials).
  In trial 24's revocation run the three cluster nodes recorded no removal of the route or
  firewall rule, so their revocation rows have 29 trials, while router0 has 30.
- results_valid: results30c without trials 24 and 26 (28 trials), a stricter subset.
- tables_5_2_5_3.md: summary of results_valid (28 trials). The report uses results30c with trial 24
  excluded (29 trials), so its figures differ slightly.
- results, results30, results30b: earlier runs, kept for the record. They are not used for the report.
