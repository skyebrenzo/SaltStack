# Usage:
# salt $MINION state.sls certs.external.nginx_deploy_reload saltenv=$SALTENV

{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}

{% if 'nginx' in stype_list %}
include:
  - nginx.config_webapps_certs_vault

nginx_443_changes:
  certs_test.vault_socket:
    - name: 'nginx_443'
    - cert_name: external-symphony
    - pod_name: {{ pod_name }}
    - hostname: localhost
    - port: 443
    - dont_error: True

nginx_test_config:
  cmd.run:
    - name: nginx -t
    - failhard: true
    - onchanges_any:
      - vault_file: nginx_webapps_public_cert
      - vault_file: nginx_webapps_private_cert
      - certs_test: nginx_443_changes

nginx_reload:
  cmd.run:
    - name: service nginx reload
    - require:
      - cmd: nginx_test_config
    - onchanges_any:
      - vault_file: nginx_webapps_public_cert
      - vault_file: nginx_webapps_private_cert
      - certs_test: nginx_443_changes

nginx_wait_until_active:
  cmd.run:
    - name: systemctl is-active --quiet nginx
    - onchanges_any:
      - vault_file: nginx_webapps_public_cert
      - vault_file: nginx_webapps_private_cert
      - certs_test: nginx_443_changes
    - retry:
        attempts: 5
        until: True
        interval: 2
        splay: 2
    - failhard: true

nginx_443_confirm:
  certs_test.vault_socket:
    - name: 'nginx_443'
    - cert_name: external-symphony
    - pod_name: {{ pod_name }}
    - hostname: localhost
    - port: 443
    - failhard: true
{% endif %}
