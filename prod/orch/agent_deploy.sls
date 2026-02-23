{% set git_token = salt['pillar.get']('pod_defaults:git_token', '') %}
{% set tgt_pods = salt.pillar.get('tgt_pods', []) %}
{% set agent_version = salt['pillar.get']('pod_default:agent_vers', '1.54.0-227')  %}
{% set mds_active = salt.pillar.get('mds_activate', true) %}
{% if saltenv == 'prod' %}
{% set tds_d = saltenv[:-3] %}
{% else %}
{% set tds_d = saltenv[:-2] %}
{% endif %}
{% set target_repo = '/data/cicd/sre-service-map' %}
{% set service = 'agent' %}
{% set master = salt['grains.get']('master', '%s-salt1'%(saltenv)) %}
    pull_config_map:
      git.latest:
        - name: git@github.com:SymphonyOSF/sre-service-map.git
        - rev: {{ saltenv }}
        - target: {{target_repo}}
        - identity: /etc/salt/keys/aws/gh_rsa

{% set service_list = salt['http.query']('https://tds.%s.isym.io/mrs/v1/ms/%s' %(tds_d,service)) | json %}
{% set serv_exist = service_list | load_json %}


{% for pod_host in tgt_pods %}
    {% set all_grains = salt.saltutil.runner('cache.grains', tgt='G@host:%s'%(pod_host), tgt_type='compound') %}
    {% set pod_name = all_grains[pod_host].get('pod_name', {}) %}
    {% set pod_vanity = salt['pillar.get'](pod_name + ':vanity_name', pod_name)  %}
    {% set agent_version = salt['pillar.get'](pod_name + ':agent_vers', agent_version)  %}
    {% set image_check = salt['http.query']('https://tds.%s.isym.io/mrs/v1/ms/%s/images/%s' %(tds_d,service,agent_version)) | json %}
    {% set image_exist = image_check | load_json %}
    {# Since were using a loop to generate a lot of states we make a macro to generate unique state IDs that we can easily reuse. #}

    {%- macro gen_id(name) -%}
     {{ name }}_{{ pod_host }}
    {%- endmacro -%}

    {# do any data collection here; if needed #}

    {% if 'agent' not in serv_exist.body %}
    {% set agent_check = gen_id('agent_check') %}
    {{agent_check}}:
      http.query:
        - name: "https://tds.{{tds_d}}.isym.io/mrs/v1/ms"
        - method: POST
        - header_list: ["Content-Type: application/json"]
        - status: 204
        - data_file: "{{target_repo}}/{{service}}/service.json"
    {% endif %}

   {# if creation has already occurred and its an update then track image and deploy if image is available #}
   {% if image_exist != 'AVAILABLE'  %}
   {# generate image deployment file #}
   {% set agent_mds_check = gen_id('agent_mds_check') %}
    {{agent_mds_check}}:
      http.query:
        - name: "https://tds.{{tds_d}}.isym.io/mds/images"
        - method: POST
        - header_list: ["Content-Type: application/json"]
        - data_render: json
        - status: 200
        - data: '{"microServiceName": "{{service}}", "tag": "{{agent_version}}", "terraformTag": "master", "sbeVersionMaj": 1, "sbeVersionMin": 54}'

    {% set wait_for_image = gen_id('wait_for_image') %}
    {{wait_for_image}}:
      http.wait_for_successful_query:
        - name: "https://tds.{{tds_d}}.isym.io/mrs/v1/ms/{{service}}/images/{{agent_version}}"
        - match: 'AVAILABLE'
        - status: 200
        - request_interval: 20

    {% endif %}
    {% set change_bit = salt['random.get_str'](length=7) %}
    {# deploy service and stop here unless this is an initial deployment #}
    {% set agent_mds_deploy = gen_id('agent_mds_deploy') %}
    {{agent_mds_deploy}}:
      http.query:
        - name: "https://tds.{{tds_d}}.isym.io/mds/deployments"
        - method: POST
        - header_list: ["Content-Type: application/json"]
        - data_render: json
        - text_out: /{{target_repo}}/{{service}}/deployments/{{pod_name}}_{{change_bit}}_deploy-{{agent_version}}
        - status: 200
        - data: '{"logicalPodNames": ["{{ pod_name }}"],"name": "{{service}}", "tag": "{{agent_version}}"}'
        - watch:
           - {{ wait_for_image }}
    {# todo - add failure state capture #}
    {% if mds_active -%}

    {# finally call nginx proxy to migrate to mds elb #}
    {% set agent_nginx_reload = gen_id('agent_nginx_reload') %}
    {{agent_nginx_reload}}:
      salt.state:
        - tgt: 'G@pod_name:{{ pod_name }} and G@stype:nginx'
        - tgt_type: compound
        - sls:
          - monitor.client.sensu.utils.silence
          - monitor.datadog.downtime_minion_1h
          - nginx.config
          - nginx.reload
        - saltenv: {{saltenv }}
        - pillar:
            mds_active: {{ mds_active }}

    {% endif %}
    {# add additional changes to subscription group based on agent requirement and more #}
{% endfor %}
