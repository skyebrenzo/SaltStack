{% from 'common/env_vars.sls' import env, pod_name %}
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

/data/symphony/ib/certs/:
  file.recurse:
    - source: salt://_a_binaries/integration_bridge/{{ env }}/{{ pod_name }}/certs
    - user: ibridge
    - group: ibridge
    - file_mode: 640
    - include_empty: True

/data/symphony/ib/application.yaml:
  file.managed:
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