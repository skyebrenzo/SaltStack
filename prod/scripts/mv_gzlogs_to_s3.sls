{% from 'common/env_vars.sls' import pod_defaults, pod_env, pod_name, pod_region, hostname %}

{% set pod_name = salt['grains.get']('pod_name', '') -%}
{% set pod_name_salt = pod_name + '-salt' -%}

{% set aws_access_key_id = salt['pillar.get'](pod_defaults + ':sym_logs_access_key', '') %}
{% set aws_secret_access_key = salt['pillar.get'](pod_defaults + ':sym_logs_secret_key', '') %}

{% from 'common/cloud_vars.sls' import cloud_provider, cloud_region, gmtoffset %}

{% set localtime_early = 3 %}
{% set utctime_early = (24-gmtoffset+localtime_early) % 24 %}

mv_gzlogs_install_python_pip:
  pkg.installed:
    - name: python2-pip
    - refresh: True
    - cache_valid_time: 600

{% for pkg in ['boto3>=1.9.164'] -%}
mv_gzlogs_install_{{ pkg }}:
  pip.installed:
    - name: {{ pkg }}
    - require:
      - pkg: python2-pip
    - upgrade: True
{% endfor -%}

/data/utils/mv_gzlogs_to_s3.py:
  file.managed:
    - source: salt://scripts/files/mv_gzlogs_to_s3.py.jinja
    - user: root
    - group: root
    - makedirs: true
    - dir_mode: 755
    - mode: 760
    - template: jinja
    - defaults:
        aws_access_key_id: {{ aws_access_key_id }}
        aws_secret_access_key: {{ aws_secret_access_key }}
        pod_env: {{ pod_env }}
        pod_name: {{ pod_name }}
        cloud_provider: {{ cloud_provider }}
        cloud_region: {{ cloud_region }}
        hostname: {{ hostname }}

  cron.present:
    - user: root
    - minute: random
    - hour: {{ utctime_early }}
