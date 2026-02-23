{% from 'common/env_vars.sls' import env,stype,cloud_provider,
                                     pod_defaults,pod_config %}
{% from 'common/gcp/bigtable.sls' import
                                  bigtable_creds_type,
                                  bigtable_project_id,
                                  bigtable_private_key_id,
                                  bigtable_private_key,
                                  bigtable_client_email,
                                  bigtable_client_id,
                                  bigtable_auth_uri,
                                  bigtable_token_uri,
                                  bigtable_auth_provider_x509_cert_url,
                                  bigtable_client_x509_cert_url
%}

{% if stype == 'tomcat' or 'tomcat' in stype %} #{
{% if cloud_provider == 'gcp' %} #{

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set gcp_creds_dir = '/data/tomcat/config/gcp' %}

tomcat_creds_gcp:
  cmd.run:
    - name: "echo cloud provider: {{ cloud_provider }}"

tomcat_creds_gcp_creds_dir:
  file.directory:
    - name: {{ gcp_creds_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - makedirs: True

tomcat_creds_bigtable_creds_file:
  file.managed:
    - name: {{ gcp_creds_dir }}/bigtable.json
    - source: salt://tomcat/files/creds_file_gcp.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - defaults:
        creds_type: {{ bigtable_creds_type }}
        project_id: {{ bigtable_project_id }}
        private_key_id: {{ bigtable_private_key_id }}
        private_key: {{ bigtable_private_key }}
        client_email: {{ bigtable_client_email }}
        client_id: {{ bigtable_client_id }}
        auth_uri: {{ bigtable_auth_uri }}
        token_uri: {{ bigtable_token_uri }}
        auth_provider_x509_cert_url: {{ bigtable_auth_provider_x509_cert_url }}
        client_x509_cert_url: {{ bigtable_client_x509_cert_url }}

{% endif %} #} # if cloud_provider
{% endif %} #} # if stype
