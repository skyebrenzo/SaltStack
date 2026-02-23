{% from 'common/env_vars.sls' import stype %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import symphony_pki_wildcard %}

{% set user = pillar['mongo']['user'] %}
{% set group = pillar['mongo']['group'] %}



{% if stype == 'mongo' or 'mongo' in stype %}

## ==========================================================
## Certs
## ==========================================================

mongo_certs_dir:
  file.directory:
    - name: /data/mongo/certs
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - file_mode: 640

mongo_certs_ca:
  certs.manage_pem_files:
    - name: /data/mongo/certs/mongoCA.pem
    - cert_name: {{ symphony_pki_wildcard }}
    - file_path: /data/mongo/certs/mongoCA.pem
    - keys:
      - ca_chain
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640


mongo_certs_db:
  certs.manage_pem_files:
    - name: /data/mongo/certs/mongodb.pem
    - cert_name: {{ symphony_pki_wildcard }}
    - file_path: /data/mongo/certs/mongodb.pem
    - keys:
        - key
        - cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

{% endif %}
