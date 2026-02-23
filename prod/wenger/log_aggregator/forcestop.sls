log-aggregator_kill:
  cmd.run:
    - name: kill -9 "`ps -ef | grep log-aggregator | grep -v grep`"; echo
    - unless: test -z "`ps -ef | grep log-aggregator | grep -v grep`"
