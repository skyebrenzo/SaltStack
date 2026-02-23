{% from 'common/env_vars.sls' import env %}

# Aws meta data works only on first boot. gce meta data works on every boot
# use cron reboot since works the same on both
# ES-6444 gce (to be un-done), ES-6567 aws (reboot cron)

pod_after_reboot_cron:
  cron.present:
    - name: systemctl start salt-minion && salt-call state.apply pod.after_reboot saltenv={{ env }}
    - user: root
    - special: '@reboot'

