{% set pod_name = salt['grains.get']('pod_name', '') -%}
{% set pod_name_salt = pod_name + '-salt' -%}

{% set sendgrid_api_key = salt['pillar.get']('pod_defaults:sendgrid:api_key', '') -%}

{% set cloud_provider = salt['grains.get']('gce_pod_region', 'None') %}

{% if 'tomcat' in grains['stype'] and 'nginx' in grains['stype'] %}

  {% set aws_access_key_id = pillar['pod_defaults']['s3_script_access_key'] -%}
  {% set aws_secret_access_key = pillar['pod_defaults']['s3_script_secret_access_key'] -%}

  install python pip:
    pkg.installed:
      - name: python2-pip

  {% for pkg in ['boto3==1.4.0','sendgrid==3.6.0'] -%}
    {{ pkg }}:
      pip.installed:
        - name: {{ pkg }}
        - require:
          - pkg: python2-pip
  {% endfor -%}

  /data/utils/auditlogs_to_s3.py:
    file.managed:
      - source: salt://scripts/files/auditlogs_to_s3.py.jinja
      - user: root
      - group: root
      - mode: 760
      - template: jinja
      - defaults:
          aws_access_key_id: {{ aws_access_key_id }}
          aws_secret_access_key: {{ aws_secret_access_key }}
          sendgrid_api_key: {{ sendgrid_api_key }}

  /data/utils/auditlogs_to_s3.py >> /data/utils/auditlogs_to_s3.log:
    cron.present:
      - user: root
      - special: '@daily'

{% endif %}

