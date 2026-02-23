{% from 'hadoop/inc.sls' import ha_namenode %}


{% if ha_namenode %}

hadoop_ha_wait:
  cmd.run:
    - name: echo "."; sleep 15; echo "."; sleep 15; echo "."; sleep 15; echo "."; sleep 15; echo "."; sleep 15; echo "."

{% else %}

hadoop_wait:
  cmd.run:
    - name: echo "."; sleep 15; echo "."; sleep 15; echo "."; sleep 15; echo "."

{% endif %}

fix_empty_state_hadoop_hadoop_wait:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
