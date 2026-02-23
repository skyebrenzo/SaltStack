
perf_test_dir:
  file.directory:
    - name: /data/perf
    - user: centos
    - group: centos
    - mode: 777
    - makedirs: true

perf_test_push:
  file.managed:
    - name: /data/perf/perf_test.tgz
    - source: salt://_a_binaries/perf_test/perf_test.tgz
    - user: centos
    - group: centos
    - mode: 644

perf_test_install:
  cmd.run:
    - name: tar -xvzf ./perf_test.tgz
    - cwd: /data/perf

perf_test_chown:
  cmd.run:
    - name: chown -R centos.centos /data/perf

