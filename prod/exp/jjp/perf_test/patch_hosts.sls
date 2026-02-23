
patch_hosts:
  file.blockreplace:
    - name: /etc/hosts
    - marker_start: "# START managed zone: pubmy hosts -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: pubmy hosts --"
    - content: |
        52.20.224.103     pubmy-prod-ause1-aha202   pubmy-prod-ause1-aha202.symphony.com
        52.21.204.212     pubmy-prod-ause1-aha206   pubmy-prod-ause1-aha206.symphony.com
        52.0.214.118      pubmy-prod-ause1-aha305   pubmy-prod-ause1-aha305.symphony.com
        52.22.119.6       pubmy-prod-ause1-aha104   pubmy-prod-ause1-aha104.symphony.com
        52.20.186.181     pubmy-prod-ause1-aha307   pubmy-prod-ause1-aha307.symphony.com
        52.21.214.124     pubmy-prod-ause1-aha205   pubmy-prod-ause1-aha205.symphony.com
        52.4.140.18       pubmy-prod-ause1-aha301   pubmy-prod-ause1-aha301.symphony.com
        52.20.200.134     pubmy-prod-ause1-aha107   pubmy-prod-ause1-aha107.symphony.com
        52.20.190.143     pubmy-prod-ause1-aha102   pubmy-prod-ause1-aha102.symphony.com
        52.21.16.142      pubmy-prod-ause1-aha201   pubmy-prod-ause1-aha201.symphony.com
        52.7.100.112      pubmy-prod-ause1-aha106   pubmy-prod-ause1-aha106.symphony.com
        52.22.119.39      pubmy-prod-ause1-aha203   pubmy-prod-ause1-aha203.symphony.com
        52.22.72.219      pubmy-prod-ause1-aha103   pubmy-prod-ause1-aha103.symphony.com
        52.3.161.149      pubmy-prod-ause1-aha303   pubmy-prod-ause1-aha303.symphony.com
        52.21.229.41      pubmy-prod-ause1-aha105   pubmy-prod-ause1-aha105.symphony.com
        52.0.81.114       pubmy-prod-ause1-aha302   pubmy-prod-ause1-aha302.symphony.com
        52.20.243.209     pubmy-prod-ause1-aha207   pubmy-prod-ause1-aha207.symphony.com
        52.3.24.248       pubmy-prod-ause1-aha101   pubmy-prod-ause1-aha101.symphony.com
        52.22.119.20      pubmy-prod-ause1-aha204   pubmy-prod-ause1-aha204.symphony.com
        52.6.15.17        pubmy-prod-ause1-aha306   pubmy-prod-ause1-aha306.symphony.com
        52.22.55.86       pubmy-prod-ause1-aha304   pubmy-prod-ause1-aha304.symphony.com
        52.7.30.136       pubmy-prod-ause1-mon1     pubmy-prod-ause1-mon1.symphony.com
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

