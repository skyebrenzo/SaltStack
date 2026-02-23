{% from 'common/env_vars.sls' import env,stype %}

{# mongo backups will be enabled on:                    #}
{#    - same node that has grain: mongo_boot=True       #}
{#    - or any node that has grain: mongo_backups=True  #}
{#                                                      #}
{# when using hidden mongo nodes in clustered pods:     #}
{#    - set mongo_backups=False on MONGO1 node          #}
{#    - set mongo_backups=True on hidden mongo node     #}
{#    - then re-run mongo.mongo_crontab salt state      #}
{#      on both nodes                                   #}
{#                                                      #}
{% set mongo_boot = salt['grains.get']('mongo_boot', False) %}
{% set mongo_backups = salt['grains.get']('mongo_backups', mongo_boot) %}

{% set bin_dir = '/data/bin' %}
{% set backup_script = bin_dir + '/mongo_backup.py' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{
{% if mongo_backups == True %} #{

{% if env == 'prod' %} #{
mongo_crontab_prod:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongo backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongo backup --"
    - content: |
        # dump mongo every hour
        10 * * * * root nice -n 1 {{ backup_script }} > /tmp/mongo_backup.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% elif env == 'hyperdrive' or env == 'deathstar' %}
mongo_crontab_vm:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongo backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongo backup --"
    - content: |
        # we don't need to dump mongo for localvm
        #10 * * * * root nice -n 1 {{ backup_script }} 7 > /tmp/mongo_backup.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% else %}
mongo_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongo backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongo backup --"
    - content: |
        # dump mongo once a day for dev/qa/uat env at 8pm EST
        10 1 * * * root nice -n 1 {{ backup_script }} 7 > /tmp/mongo_backup.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% endif %} #}  # if prod

{% else %}
mongo_crontab_off:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: mongo backup -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: mongo backup --"
    - content: |
        # backups disabled
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% endif %} #}  # if mongo_backups

{% endif %} #}  # if stype

