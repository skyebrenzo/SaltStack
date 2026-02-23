hbase_pkill:
  cmd.run:
    - name: pkill -u hbase > /dev/null 2>&1; echo

{% set users_list = ['nginx','tomcat', 'hadoop', 'solr', 'kafka', 'mongod', 'xpod',
                    'zookeeper', 'sensu'] %}

{% for user in users_list %}
force_stop_{{ user }}:
  cmd.run:
    - name: pkill -u {{ user }} > /dev/null 2>&1; echo
{% endfor %}

{% for user in users_list %}
force_stop_kill_{{ user }}:
  cmd.run:
    - name: pkill -9 -u {{ user }} > /dev/null 2>&1; echo
{% endfor %}
