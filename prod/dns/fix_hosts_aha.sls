{% from 'common/env_vars.sls' import old_pod,hostname,domain %}

dns_fix_hosts_dev12:
  file.blockreplace:
    - name: /etc/hosts
    - marker_start: "# START AHA POD {{ old_pod }}-dev-ausw2-aha -DO-NOT-EDIT"
    - marker_end: "# END ANA POD {{ old_pod }} --"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
    - content: |
        10.97.3.13     dev12-dev-ausw2-aha1.symphony.com dev12-dev-ausw2-aha1
        10.97.3.218    dev12-dev-ausw2-aha2.symphony.com dev12-dev-ausw2-aha2
        10.97.4.191    dev12-dev-ausw2-aha3.symphony.com dev12-dev-ausw2-aha3

dns_fix_hosts_gle:
  file.blockreplace:
    - name: /etc/hosts
    - marker_start: "# START AHA POD {{ old_pod }}-euw1-aha -DO-NOT-EDIT"
    - marker_end: "# END ANA POD {{ old_pod }} --"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
    - content: |
        10.0.2.238     gle-euw1-aha1.symphony.com gle-euw1-aha1
        10.0.2.229     gle-euw1-aha2.symphony.com gle-euw1-aha2
        10.0.3.8       gle-euw1-aha3.symphony.com gle-euw1-aha3

