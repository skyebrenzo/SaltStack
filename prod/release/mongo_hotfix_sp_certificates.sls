{% from 'common/env_vars.sls' import hostname,stype,domain,user,group %}

{# To Run:  #}
{# salt '*aha1' state.sls release.mongo_hotfix pillar="{'hotfix_file': 'hotfixes/<HOTFIX_FILE>'}" saltenv=prod #}

{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set hotfix_file = salt['pillar.get']('hotfix_file') %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set env = salt['grains.get']('env') %}

{% set certs_src  =  'salt://_a_binaries/certs/sp-certificates' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if env == 'dev' or env == 'qa' or env == 'uat' or env == 'prod' %}

{% if stype == 'mongo' or 'mongo' in stype %}

release_run_mongo_hotfixes_starting:
  cmd.run:
    - name: echo "Starting..."

release_mongo_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_hotfixes_copy_file:
  file.managed:
    - name: {{ utils_dir }}/{{ hotfix_file }}
    - source: salt://release/files/{{ hotfix_file }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

{% if env == 'dev' %}

release_run_sp_certificates_copy_dev:
  file.managed:
    - name: {{ hotfixes_dir }}/sp-dev
    - source: {{ certs_src }}/sp-dev
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

release_run_sp_certificates_copy_qa:
  file.managed:
    - name: {{ hotfixes_dir }}/sp-qa
    - source: {{ certs_src }}/sp-qa
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

{% else %}

release_run_sp_certificates_copy:
  file.managed:
    - name: {{ hotfixes_dir }}/sp-{{ env }}
    - source: {{ certs_src }}/sp-{{ env }}
    - mode: 444
    - user: {{ user }}
    - group: {{ group }}

{% endif %}

release_run_mongo_hotfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

release_run_mongo_hotfixes_stopping:
  cmd.run:
    - name: echo stopping...

{% else %}

release_run_mongo_hotfixes_mongo_not_in_stype:
  cmd.run:
    - name: echo "Mongo is not present in stype. Skipping instance."

{% endif %}

{% else %}

copy_not_possible:
  cmd.run:
    - name: echo "no certificate for this environment"

{% endif %}
