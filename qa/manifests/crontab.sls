{% from 'common/env_vars.sls' import env,stype,repo_base_url,pod_defaults %}

{% set bin_dir = '/srv/bin/manifests' %}
{% set dump_script = 'get-manifests.py' %}

manifest_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: manifests -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: manifests --"
    - content: |
        # dump manifest from manifests API server every 6 hours
        0 */6 * * * root {{ bin_dir }}/{{ dump_script }} --env {{ env }} >> /var/log/manifests/manifests-`date +\%Y-\%m-\%d`.log
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True
