yum clean all:
  cron.present:
    - user: root
    - minute: 5
    - hour: 15
