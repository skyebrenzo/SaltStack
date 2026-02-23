{% from 'common/env_vars.sls' import stype_list,pod_name %}

{% from 'nginx/inc.sls' import user,group,certs_dir,certs,cert %}

{% if 'nginx' in stype_list %}

nginx_webapps_certs_dir:
  file.directory:
    - name: {{ certs_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 440

nginx_webapps_public_cert:
  file.managed:
    - name: {{ certs_dir }}/{{pod_name}}-public-chain.pem
    - source: salt://_a_binaries/ssl_certDB/certs_by_pod/{{pod_name}}/{{ pod_name }}-public-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 440

nginx_webapps_private_cert:
  file.managed:
    - name: {{ certs_dir }}/{{pod_name}}-private.pem
    - source: salt://_a_binaries/ssl_certDB/certs_by_pod/{{ pod_name }}/{{pod_name}}-private.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 440

{% endif %}  {# if stype #}
