
{% set perf_id = salt['grains.get']('perf_test_id') %}

run_perf_start:
  cmd.run:
    - name: echo "starting..."

run_perf_test:
  cmd.run:
    - name: echo "cd /data/perf; ./run_macro.sh {{ perf_id }} > /tmp/perf_test.out 2>&1 &"

run_perf:
  cmd.run:
    - name: cd /data/perf; ./run_macro.sh {{ perf_id }} > /tmp/perf_test.out 2>&1 &

run_perf_stop:
  cmd.run:
    - name: echo "stopping..."

