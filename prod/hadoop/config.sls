{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

{% for service_user in ['hbase', 'hadoop'] %} #{

# keys are generated on the salt master and pushed out to the hadoop master and nodes
#
#  hadoop_config_pod_keys_{{ service_user }}_keygen:
#    cmd.run:
#      - name: ssh-keygen -f /data/{{ service_user }}/.ssh/id_rsa
#      - unless: test -e /data/{{ service_user }}/.ssh/id_rsa
#      - runas: {{ service_user }}
#
#  hadoop_config_authorize_keys_{{ service_user }}:
#    cmd.run:
#      - name: cat /data/{{ service_user }}/.ssh/id_rsa.pub > /data/{{ service_user }}/.ssh/authorized_keys
#      - unless: test -e /data/{{ service_user }}/.ssh/authorized_keys
#      - runas: {{ service_user }}

{% for host in ['0.0.0.0', '127.0.0.1', hostname, hostname + '.' + domain, 'localhost'] %} #{
  hadoop_config_known_hosts_{{ service_user }}_{{ host }}:
    cmd.run:
      - name: ssh-keyscan {{ host }} >> /data/{{ service_user }}/.ssh/known_hosts
      - runas: {{ service_user }}
      - unless: grep '^{{ host }} ' /data/{{ service_user }}/.ssh/known_hosts
{% endfor %} #}

{% endfor %} #}
