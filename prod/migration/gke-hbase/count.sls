{% from 'common/env_vars.sls' import pod_eid,stype %}

{% if ( stype == 'hmaster' or 'hmaster' in stype ) -%}
soft_dependencies:
  pkg.installed:
    - pkgs:
      - parallel

copy_hbase_count_script:
  file.managed:
    - name : '/tmp/count-p.sh'
    - user: root
    - group: root
    - mode: 755
    - source: salt://migration/gke-hbase/files/count-p.sh.jinja
    - template: jinja
    - defaults:
        pod_eid: {{ pod_eid }}

cmd_hbase_count_script:
    cmd.run:
    - name: /tmp/count-p.sh 75% /tmp/hbase-count-{{ pod_eid }}.log

count_collect_salt-master:
   # this will collect the result on salt master at
   #  /var/cache/salt/master/minions/<MINION>/files/tmp/hbase-count-<PODID>.log
  module.run:
    - name: cp.push
    - path: /tmp/hbase-count-{{ pod_eid }}.log
{% endif -%}
