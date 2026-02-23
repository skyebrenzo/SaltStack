{% set consul_server = 'https://sym-infra-' + saltenv + '-consul.symphony.com:8080' %}
{% set consul_token = salt['pillar.get']('pod_defaults:consul_sync_token', consul_token) %}
{% set cert_path = '/data/salt/_a_binaries/certs/webrtc' %}
{% set consul_token = salt['pillar.get']('pod_defaults:consul_sync_token', consul_token) %}
{% set tgt_pods = salt.pillar.get('tgt_pods', {}) %}
{% set master = salt['grains.get']('master', '%s-salt1'%(saltenv)) %}
{% if master == 'localhost' %}
  {% set master = saltenv + '-salt1' %}
{% endif %}

{% for pod_host in tgt_pods %}
    {% set all_grains = salt.saltutil.runner('cache.grains', tgt='G@host:%s'%(pod_host), tgt_type='compound') %}
    {% set pod_name = all_grains[pod_host].get('pod_name', {}) %}
    {% set pillar_pod = salt.saltutil.runner('pillar.show_pillar', minion=pod_host) %}
    {% set pod_vanity = pillar_pod[pod_name].get('vanity_name') %}
    {% set rtc_cloud_cs = pillar_pod[pod_name].get('rtc_cloud_cs', False) %}

    {% set unique_keystore = pillar_pod[pod_name].get('onprem_rtc_media', false) %}
    {% set base_path = '/v1/kv/' + saltenv + '/infra/' + pod_name  %}
    {% set jwt_clientkey_raw = cert_path + '/' + pod_vanity + '/' + pod_vanity + '_webrtc.pem' %}

    {% set mbr_clientkey_raw = cert_path + '/' + pod_vanity + '/' + pod_vanity + '_mbr.key' %}


    {# macro loop to geno generate unique state IDs #}
    {%- macro gen_id(name) -%}
     {{ name }}_{{ pod_host }}
    {%- endmacro -%}
{% if rtc_cloud_cs != True %}




    {% if unique_keystore == False %}
    {% set keystore_pass = salt['random.hash'](value=pod_name, algorithm='md5') %}
    {% set key_appid = 'rtc-signaling-%s'% (pod_vanity)  %}
    {% set new_key = 0 %}
    {% set redis_key = salt['cmd.run']('openssl rand -base64 32') %}
    {% else %}
    {% set new_key = 1 %}
    {% set keystore_pass = pillar_pod[pod_name].get('webrtc_keystore_password') %}
    {% set key_appid = pillar_pod[pod_name].get('webrtc_signaling_appid', 'rtc-signaling-%s'%pod_vanity)  %}
    {% set redis_key = salt['cmd.run']('openssl rand -base64 32') %}
    {% endif %}


    {% set mbr_key = gen_id('mbr_key') %}
    {{mbr_key}}:
      cmd.run:
        - name: /data/scripts/rtc_deploy_mbr_key.sh -p {{pod_name}} -v {{ pod_vanity}}  -e {{ saltenv }}

    {% set keypass_rtc = gen_id('keypass_rtc') %}
    {{keypass_rtc}}:
      cmd.run:
        - name: /data/scripts/rtc_keystore_create.sh -p {{ keystore_pass }} -k {{ pod_vanity}} -t {{ new_key }}
        - reload_pillar: True


    {% if salt['file.file_exists' ](jwt_clientkey_raw)  %}
    {% set mbr_clientkey = salt['cmd.run']('cat %s ' % mbr_clientkey_raw) %}
    {% set jwt_clientkey = salt['cmd.run']('cat %s' % jwt_clientkey_raw) %}

    {% set addons = salt['pillar.get']('addons', '') %}
    {% set keypass_pillar = gen_id('keypass_pillar') %}
    {{keypass_pillar}}:
      file.serialize:
        - name: /srv/pillar/{{saltenv}}/pods/{{pod_name}}.sls
        - formatter: yaml
        - merge_if_exists: True
        - create: False
        - backup: /srv/pillar/{{saltenv}}/pods/{{pod_name}}_sls_backup
        - serializer_opts:
          - explicit_start: True
          - default_flow_style: False
          - indent: 2
        - dataset:
            {{ pod_name }}:
              webrtc_signaling_appid: {{key_appid}}
              webrtc_keystore_password: {{keystore_pass}}
              webrtc_conf_url: https://{{ pod_vanity }}.symphony.com/rtc/cs
              onprem_rtc_media: true
              rtc_cloud_cs: True
              rtc:
                rtc.jwt.publicKey: '{{ mbr_clientkey }}'
                jwt.clientKey: '{{ jwt_clientkey }}'
                cs:
                  st: true
                  common.security.encryptionKey: '{{ redis_key }}'
                  conference.userData.encryptionKey: '{{ redis_key }}'
                  mediabridge.jwt.key: '{{ mbr_clientkey }}'
              {{ addons }}
        - watch:
          - {{keypass_rtc}}
        - reload_pillar: True
    {% set consul_map = {'rtc/jwt.clientKey': jwt_clientkey, 'rtc/rtc.jwt.publicKey': mbr_clientkey, 'rtc/cs/mediabridge.jwt.key': mbr_clientkey, 'rtc/cs/conference.UserData.encryptionKey': redis_key,'rtc/cs/common.security.encryptionKey': redis_key, 'webrtc_signaling_appid': key_appid} %}

    {% for x,y in consul_map.items() %}
    consul_store_{{ loop.index}}:
      module.run:
        - name: consul.put
        - consul_url: "{{ consul_server}}"
        - token: {{ consul_token}}
        - value: {{y|yaml_encode}}
        - key: "{{base_path}}/{{x}}"

    {% endfor %}
    {# call rtc configure to migrate to cloud components #}
    {# if the below fails, try running directly for the specified pod, the pod_name matching may be #}
    {# unconventional for the deployed pod #}
    {% set key_rtc_pod = gen_id('key_rtc_pod') %}
    {{key_rtc_pod}}:
      salt.state:
        - tgt: 'E@{{ pod_name }}-* and G@stype:tomcat'
        - tgt_type: compound
        - sls:
          - webrtc.config_webrtc_keystore
        - saltenv: {{saltenv }}

    {# activate service_account user #}
    {% set service_rtc_pod = gen_id('service_rtc_pod') %}
    {{service_rtc_pod}}:
      salt.state:
        - tgt: 'E@{{ pod_name }}-* and G@stype:mongo'
        - tgt_type: compound
        - sls:
          - webrtc.config_webrtc_user
        - saltenv: {{saltenv }}
        - pillar:
            rtc_cloud_cs: True
    {% endif %}

{% endif %}
{# sync pillars script #}
{% endfor %}
