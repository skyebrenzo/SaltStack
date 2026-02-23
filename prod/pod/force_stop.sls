{% set users_list = ['sensu', 'telegraf', 
                     'elasticsearch', 'logstash', 
                     'dlp', 'xpod', 'tomcat', 'nginx', 
                     'hbase', 'hadoop', 'solr', 
                     'kafka', 'zookeeper', 'mongod','dd-agent'] %}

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
