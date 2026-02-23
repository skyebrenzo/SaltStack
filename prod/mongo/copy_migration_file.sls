{% set env = salt['grains.get']('env') %}

{% set certs_src  =  'salt://_a_binaries/certs/sp-certificates' %}

{% if env == 'dev' or env == 'qa' or env == 'uat' or env == 'prod' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

release_mongo_hotfixes_dir:
  file.directory:
    - name: /data/utils/hotfixes
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfixes_copy_file:
  file.managed:
    - name: /data/utils/migration/1-54-0/SP-ESDS-177-sp-cert-{{ env }}.js
    - source: salt://release/files/hotfixes/ESDS-177-sp-cert-{{ env }}.js
    - mode: 755
    - user: root
    - group: root

{% if env == 'dev' %}

release_run_sp_certificates_copy_dev:
  file.managed:
    - name: /data/utils/hotfixes/sp-dev
    - source: {{ certs_src }}/sp-dev
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

release_run_sp_certificates_copy_qa:
  file.managed:
    - name: /data/utils/hotfixes/sp-qa
    - source: {{ certs_src }}/sp-qa
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

{% else %}

release_run_sp_certificates_copy:
  file.managed:
    - name: /data/utils/hotfixes/sp-{{ env }}
    - source: {{ certs_src }}/sp-{{ env }}
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

{% endif %}

{% else %}

copy_not_necessary:
  cmd.run:
    - name: echo "no certificate for this environment"

{% endif %}