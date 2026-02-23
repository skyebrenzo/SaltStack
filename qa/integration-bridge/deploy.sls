{% from 'common/env_vars.sls' import env, pod_name, pod_region,
                                     cloud_provider, use_cloud_salt_files %}
{% from 'integration-bridge/inc.sls' import apps, base, ib_host, passwords %}
{% from 'zk/vers.sls' import vers_major, vers_minor, vers_patch %}

{% set podversion = vers_major|string + '.' + vers_minor|string + '.' + vers_patch|string %}

{% if ib_host %}
install_integration_bridge_deps:
  pkg.installed:
    - pkgs:
      - python-setuptools
      - python-devel
      - python2-pip

install_integration_bridge_pip_deps:
  pip.installed:
    - pkgs:
      - jinja2
      - argparse
      - pyyaml
      - attrdict
      - six
      - requests
    - upgrade: True

{% for package, version in base.iteritems() %}
  {% if version|lower == 'latest' %}
{{ package }}:
  pkg.latest:
    - refresh: True
  {% else %}
{{ package }}:
  pkg.installed:
    - refresh: True
    - version: {{ version }}
  {% endif %}
{% endfor %}

{% for app, appinfo in apps.iteritems() %}
{% if not (app == 'salesforce-symphony-integration' and podversion > '1.55.3') %}
{% if appinfo['version']|lower == 'latest' %}
{{ app }}:
  pkg.latest:
    - refresh: True
  {% else %}
{{ app }}:
  pkg.installed:
    - refresh: True
    - version: {{ appinfo['version'] }}
{% endif %}
{% endif %}
{% endfor %}

{% if cloud_provider == 'aws' and use_cloud_salt_files == True %}
ibridge_deploy_certs_s3:
  cmd.run:
    - name: aws s3 sync --region {{ pod_region }} s3://{{ env }}-salt-ause1-files/integration_bridge/{{ env }}/{{ pod_name }}/certs/ /data/symphony/ib/certs_s3

ibridge_deploy_certs_s3_perms:
  file.directory:
    - name: /data/symphony/ib/certs_s3
    - user: ibridge
    - group: ibridge
    - dir_mode: 750
    - file_mode: 640
    - recurse:
      - user
      - group
      - mode
{% else %}
ibridge_deploy_certs:
  file.recurse:
    - name: /data/symphony/ib/certs
    - source: salt://_a_binaries/integration_bridge/{{ env }}/{{ pod_name }}/certs
    - user: ibridge
    - group: ibridge
    - file_mode: 640
    - include_empty: True
{% endif %}

ibridge_deploy_app_yaml:
  file.managed:
    - name: /data/symphony/ib/application.yaml
    - source: salt://integration-bridge/files/application.yaml
    - user: ibridge
    - group: ibridge
    - file_mode: 640
    - template: jinja


/opt/symphony/ib-provisioning/install.py:
  cmd.run:
    - name: python /opt/symphony/ib-provisioning/install.py -a deploy -f /data/symphony/ib/application.yaml
    - cwd: /
{% endif %}
