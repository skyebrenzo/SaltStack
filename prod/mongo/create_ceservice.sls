{% from 'common/env_vars.sls' import pod_config,env,stype,hostname,domain,zk_quorum %}

{% set wenger_dir = '/data/utils' %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set shared_key = salt['pillar.get'](pod_config + ':ceservice_pw', '') %}

{# safe to run on all mongo instances since we check which one is the master in the onlyif clause #}
{% if stype == 'mongo' or 'mongo' in stype %} #{

{# sudo /data/utils/sbin/wenger.sh service-account -accountName ceservice -displayName "Content%20Export%20Service" #}

{% if shared_key is defined and shared_key != '' %}
ceservice_account:
  cmd.run:
    - name: ./sbin/wenger.sh service-account -accountName ceservice -accountType CONTENT_EXPORT_SERVICE -sharedKey '{{ shared_key }}' -podDomain {{ domain }} -displayName "Content%20Export%20Service"
    - cwd: {{ wenger_dir }}
    - runas: {{ user }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore
      - VMARGS: ' -Dcom.symphony.hazelcast.serverConfigFileName=hazelcast-local.xml -Dcom.symphony.hazelcast.clientEnabled=false '
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %}

{% endif %}

