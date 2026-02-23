{% from 'common/env_vars.sls' import env,stype %}

{% set bin_dir = '/data/bin' %}
{% set purge_script = bin_dir + '/purge_elasticsearch.py' %}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype %}

{% if env == 'prod' %}
elasticsearch_crontab_prod:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: elasticsearch purge -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: elasticsearch purge --"
    - content: |
        # dump elasticsearch every hour
        11 * * * * root {{ purge_script }} > /tmp/purge_elasticsearch.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% elif env == 'hyperdrive' or env == 'deathstar' %}
elasticsearch_crontab_vm:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: elasticsearch purge -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: elasticsearch purge --"
    - content: |
        # we don't need to dump elasticsearch for localvm
        #11 * * * * root {{ purge_script }} > /tmp/purge_elasticsearch.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% else %}
elasticsearch_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: elasticsearch purge -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: elasticsearch purge --"
    - content: |
        # dump elasticsearch once a day for dev/qa/uat env at 8pm EST
        11 1 * * * root {{ purge_script }} > /tmp/purge_elasticsearch.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
{% endif %}

{% endif %}

