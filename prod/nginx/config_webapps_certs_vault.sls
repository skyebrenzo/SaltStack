{% from 'common/env_vars.sls' import stype_list,env,pod_name %}
{% from 'nginx/inc.sls' import user,group,certs_dir %}

{% if 'nginx' in stype_list %}

nginx_webapps_certs_dir:
  file.directory:
    - name: {{ certs_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 440

nginx_webapps_public_cert:
  vault_file.managed:
    - name: {{ certs_dir }}/{{ pod_name }}-public-chain.pem
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('external-symphony', pod_name=pod_name) }}
    - vault_key: [ cert, ca_chain ]
    - user: {{ user }}
    - group: {{ group }}
    - mode: 440

nginx_webapps_private_cert:
  vault_file.managed:
    - name: {{ certs_dir }}/{{pod_name}}-private.pem
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('external-symphony', pod_name=pod_name) }}
    - vault_key: key
    - user: {{ user }}
    - group: {{ group }}
    - mode: 440

{% endif %}  {# if stype #}
