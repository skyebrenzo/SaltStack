{% from 'common/env_vars.sls' import domain,stype,pod_config,hostname %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}
{% set pod_url = 'https://' + vanity_name + '.' + domain %}
{% set retention_dir = '/data/sftp/retention' %}

{% set tomcat_dir = '/opt/tomcat' %}
{% set cecs_dir = tomcat_dir + '/symphony_cecs' %}

{% set mongo_node = salt['grains.get']('mongos')[0] %}
{% set mongo_bin = '/opt/mongo/bin/mongo' %}

{% if stype == 'sftp' or 'sftp' in stype %}
cecs_properties_dir:
  file.directory:
    - name: {{ cecs_dir }}
    - mode: 755
    - user: tomcat
    - group: tomcat
    - makedirs: true
    - recurse:
        - user
        - group

cecs_add_tomcat_to_sftp_group:
  cmd.run:
    - name: usermod -a -G sftponly tomcat

{#
  case 1:
    condition: existing '^sharedKey=$'
    action: get shared key from mongo and append to configuration.properties
    action: remove '^sharedKey=$' line
  case 2:
    condition: existing '^sharedKey=<KEY>$'
    action: get shared key from mongo and append to configuration.properties
    action: remove previous '^sharedKey=<KEY>$' line
  case 3:
    condition: missing '^sharedKey.*'
    action: leave alone, CECS has already consumed key and generated
            the local encrypted key file(s)
-#}

{#
  Manage configuration.properties file only if CECS has not consumed it and processed it
  Once it is processed the file will contain "selfHealthCheck=true", "webcontrollerURL" and "version"
-#}
cecs_property_file:
  file.managed:
    - name: {{ cecs_dir }}/configuration.properties
    - source: salt://symphony/files/cecs.jinja
    - mode: 644
    - user: tomcat
    - group: tomcat
    - template: jinja
    - defaults:
        pod_url: {{ pod_url }}
        retention_dir: {{ retention_dir }}
    - unless:
        - grep -E '^selfHealthCheck=true$' {{ cecs_dir }}/configuration.properties
        - grep -E '^webcontrollerURL=http' {{ cecs_dir }}/configuration.properties
        - grep -E '^version=' {{ cecs_dir }}/configuration.properties

cecs_mongo_query_file:
  file.managed:
    - name: {{ cecs_dir }}/find_shared_key.js
    - source: salt://symphony/files/find_shared_key.js
    - mode: 644
    - user: tomcat
    - group: tomcat

{% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}

cecs_properties_file:
  cmd.run:
    - name: /usr/bin/mongo mongodb://{{ mongodb_atlas_hosts }}/maestro?replicaSet={{ mongodb_atlas_replica_set }} --ssl --authenticationDatabase admin --username {{ mongodb_atlas_username }} --password {{ mongodb_atlas_password }} --quiet {{ cecs_dir }}/find_shared_key.js | grep -v NETWORK >> {{ cecs_dir }}/configuration.properties
    - runas: root
    - unless:
        - grep -E '^selfHealthCheck=true$' {{ cecs_dir }}/configuration.properties
        - grep -E '^webcontrollerURL=http' {{ cecs_dir }}/configuration.properties
        - grep -E '^version=' {{ cecs_dir }}/configuration.properties

{% else %}

cecs_properties_file:
  cmd.run:
    - name: {{ mongo_bin }} {{ mongo_node }}.{{ domain }}:27017/maestro --ssl --sslAllowInvalidCertificates --quiet {{ cecs_dir }}/find_shared_key.js >> {{ cecs_dir }}/configuration.properties
    - runas: root
    - unless:
        - grep -E '^selfHealthCheck=true$' {{ cecs_dir }}/configuration.properties
        - grep -E '^webcontrollerURL=http' {{ cecs_dir }}/configuration.properties
        - grep -E '^version=' {{ cecs_dir }}/configuration.properties

{% endif %}
{% endif %}
