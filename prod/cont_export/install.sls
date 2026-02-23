{% from 'cont_export/files/vars.jinja' import tomcat_script, symphony_cecl_server_script, symphony_onprem_script, user_centos, qa_email, support_email, engineering_ce_alerts with context %}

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

{% if (env == 'prod') and (hostname in elasticsearchMaster) %}

python-pip-pkg:
  pkg.installed:
    - name: python2-pip

elasticsearch:
  pip.installed

sendgrid:
  pip.installed

{% endif %}

{% if (env == 'uat') and (hostname in elasticsearchMaster) %}

python-pip-pkg:
  pkg.installed:
    - name: python2-pip

elasticsearch:
  pip.installed

sendgrid:
  pip.installed

{% endif %}

{% if (env == 'qa') and (hostname in elasticsearchMaster) %}

{% set engineering_ce_alerts = 'qa_alert@symphony.com' %}
{% set support_alert = 'qa_alert@symphony.com' %}

python-pip-pkg:
  pkg.installed:
    - name: python2-pip

elasticsearch:
  pip.installed

sendgrid:
  pip.installed

{% endif %}
