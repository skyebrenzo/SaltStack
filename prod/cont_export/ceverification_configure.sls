{% from 'cont_export/files/vars.jinja' import support_email, user_centos with context %}

{% set api_key = salt['pillar.get']('pod_defaults:sendgrid:api_key', '') %}
{% set elasticsearchMaster = salt['cmd.run']('curl -s localhost:9200/_cat/master') %}
{% set hostname = grains['id'] %}
{% set env = grains['env'] %}

{% if not salt['file.directory_exists' ]('/data/elasticsearch') %}
/data/elasticsearch:
  file.directory:
    - user: {{ user_centos }}
    - group: {{ user_centos }}
{% endif %}

{% if hostname in elasticsearchMaster %}

python-pip-pkg:
  pkg.installed:
    - name: python2-pip

elasticsearch:
  pip.installed

sendgrid:
  pip.installed

{% endif %}
