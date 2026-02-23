{% from 'common/env_vars.sls'           import env,hostname,domain,pod_config,pod_defaults,repo_base_url,pod_name,zk_quorum %}
{% from 'common/jolokia.sls'            import jolokia_jar, jolokia_ver -%}
{% from 'common/jolokia.sls'            import solr -%}
{% from 'solr/env_vars.sls'             import solr_pid_file -%}
{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}
{% set solr_server = hostname + '.' + domain %}
{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:solr', False) %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
  {% if use_vault %}
  - solr.config_certs_vault
  {% else %}
  - solr.config_certs

{% endif %}
{% set zkcli = '/opt/solr/scripts/cloud-scripts/zkcli.sh' %}
{% set zkhost = '-zkhost ' + zk_quorum + '/solr' %}
{% set solr_port = pillar['solr']['port'] %}
{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}
{% set solr_collections_zip = 'solr-4.10.2-collections.tgz' %}
{% set default_allinone = salt['pillar.get'](pod_config + ':allinone', False) %}
{% set default_allinone_ha = salt['pillar.get'](pod_config + ':allinone_ha', False) %}
{% set allinone = salt['grains.get']('allinone', default_allinone) %}
{% set allinone_ha = salt['grains.get']('allinone_ha', default_allinone_ha) %}
{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_config + ':solr_min_heap_size', '1400') + 'm' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_config + ':solr_max_heap_size', '1400') + 'm' %}
{% set num_shards = salt['pillar.get'](pod_defaults + ':solr_num_shards', '1') -%}
{% set num_shards = salt['pillar.get'](pod_config + ':solr_num_shards', num_shards) -%}
{% set kill_on_oom_opts = '-XX:OnOutOfMemoryError="kill -15 %p"' %}
{% set topology = salt['pillar.get'](pod_config + ':topology') %}
# ==========================================================
#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set gc_tune = salt['pillar.get'](pod_config + ':gc_tune', '-XX:+UseParallelGC') %}
#set GC variables for 3m, ca1x3
{% elif topology in ['ca_1x3','3m'] %}
{% set gc_tune = salt['pillar.get'](pod_config + ':gc_tune', '-XX:+UseParallelGC') %}
#set GC variables for Clustered
{% elif topology in ['ca_8x5','ca_7x5','ca_6x5','ca_8x9'] %}
{% set gc_tune = salt['pillar.get'](pod_config + ':gc_tune', '-XX:+UseParallelGC') %}
#set GC variables for unknown typology
{% else %}
{% set gc_tune = salt['pillar.get'](pod_config + ':gc_tune', '-XX:+UseParallelGC') %}
{% endif %}
#pod default or hardcoded default
{% set gc_tune = salt['pillar.get'](pod_defaults + ':gc_tune', gc_tune) %}
#pod specific or pod default
{% set gc_tune = salt['pillar.get'](pod_config + ':gc_tune', gc_tune) %}
# ==========================================================
#SSL Related Properties - SOLR IN SH
{% set ssl_keystore = '/data/solr/certs/keystore' %}
{% set ssl_truststore = '/data/solr/certs/symphony_truststore' %}
{% set ssl_keystore_type = 'JKS' %}
{% set ssl_truststore_type = 'JKS' %}
{% set ssl_need_client_auth = 'false' %}
{% set ssl_want_client_auth = 'false' %}
## ==========================================================
## Certs
## ==========================================================



# # temp work around for jetty bug
# solr_install_clear_symphony_public_pem:
#   cmd.run:
#     - name: /usr/java/default/bin/keytool -delete -alias symphonywildcard -keystore /usr/java/default/jre/lib/security/cacerts -storepass changeit -noprompt; echo
# # temp work around for jetty bug
# solr_install_symphony_public_pem:
#   cmd.run:
#     - name:  /usr/java/default/bin/keytool -importcert -file /data/solr/certs/symphony-public.pem  -alias symphonywildcard -keystore /usr/java/default/jre/lib/security/cacerts -storepass changeit -trustcacerts -noprompt
#     - unless: /usr/java/default/bin/keytool -list -alias symphonywildcard -keystore /usr/java/default/jre/lib/security/cacerts -storepass changeit
# #    - listen_in:
# #      - service: solr

{% if solr_vers == "4.10.2-2" %}
solr_enviroment_properties:
  file.managed:
    - name: /data/solr/resources/environment.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - contents: |
        JAVA_MIN_HEAP={{ max_heap_size }}
        JAVA_MAX_HEAP={{ min_heap_size }}
        NUM_SHARDS= {{ num_shards }}
        ZK_QUORUM="{{ zk_quorum }}/solr"
        ON_OOM={{ kill_on_oom_opts }}
        JOLOKIA_JAR={{ jolokia_jar }}
        JOLOKIA_PORT={{ solr.port }}
        SOLR_PID_FILE={{ solr_pid_file }}
#    - listen_in:
#      - service: solr
{% endif %}

{% if solr_vers == "6.6.4-2" %}
solr_in_sh:
  file.managed:
    - name: /etc/default/solr.in.sh
    - source: salt://solr/files/solr.in.sh.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
      zk_quorum: {{ zk_quorum }}
      min_heap_size: {{ min_heap_size }}
      max_heap_size: {{ max_heap_size }}
      solr_server: {{ solr_server }}
      ssl_keystore: {{ ssl_keystore }}
      ssl_truststore: {{ ssl_truststore }}
      ssl_keystore_type: {{ ssl_keystore_type }}
      ssl_truststore_type: {{ ssl_truststore_type }}
      ssl_need_client_auth: {{ ssl_need_client_auth }}
      ssl_want_client_auth: {{ ssl_want_client_auth }}
      keystore_pw: {{ keystore_pw }}
      truststore_pw: {{ truststore_pw }}
      gc_tune: {{ gc_tune }}
{% endif %}

{% if solr_vers == "4.10.2-2" %}
solr_config_systemd_service:
  file.managed:
    - name: /etc/systemd/system/solr.service
    - source: salt://solr/files/solr_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
      truststore_pw: {{ truststore_pw }}

solr_xml:
  file.managed:
    - name: /data/solr/collections/solr.xml
    - source: salt://solr/files/solr.xml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
        host: {{ solr_server }}
        port: {{ solr_port }}
#    - listen_in:
#      - service: solr

solr_jetty_xml:
  file.managed:
    - name: /data/solr/etc/jetty.xml
    - source: salt://solr/files/jetty.xml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
        keystore_pw: {{ keystore_pw }}
        port: {{ solr_port }}
#    - listen_in:
#      - service: solr

solr_collections1:
  cmd.run:
    - name: rm -rf /data/solr/collections/collection1
    - onlyif: test -d /data/solr/collections/collection1
#    - listen_in:
#      - service: solr
# archive doesn't seem to work with password protected repo url
#solr_collections:
#  archive.extracted:
#    - name: /data/solr/collections
#    - source: {{ repo_base_url }}/artifactory/services/solr/solr/4.10.2/solr-4.10.2-collections.tgz
#    - source_hash: md5=979bf52b687d1387b533f3ae65bbe2a6
#    - archive_format: tar
#    - if_missing: /data/solr/collections/directory
#    - if_missing: /data/solr/collections/room
#    - if_missing: /data/solr/collections/socialmessage
#    - listen_in:
#      - service: solr

solr_collections_get_zip:
  cmd.run:
    - name: wget --no-check-certificate -O {{ solr_collections_zip }} '{{ repo_base_url }}/artifactory/services/solr/solr/4.10.2/{{ solr_collections_zip }}'
    - cwd: /data/solr/collections
    - runas: {{ user }}
    - unless: test -f /data/solr/collections/{{ solr_collections_zip }}

solr_collections_do_unzip:
  cmd.run:
    - name: tar -xvzf {{ solr_collections_zip }}
    - cwd: /data/solr/collections
    - runas: {{ user }}
    - unless: test -d /data/solr/collections/directory
    - unless: test -d /data/solr/collections/room
    - unless: test -d /data/solr/collections/socialmessage
#    - listen_in:
#      - service: solr
{% endif %}

solr_collections_webdir:
  file.directory:
    - name: /opt/solr/solr-webapp
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - recurse:
      - user
      - group    
