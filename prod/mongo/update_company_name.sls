{% from 'common/env_vars.sls' import stype %}

{# Usage salt $MINION state.apply mongo.update_company_name pillar="{'company_name': 'Site Reliability Engineering'}" saltenv=dev #}

{% set company_name = salt['pillar.get']('company_name') -%}

{% if stype == 'mongo' or 'mongo' in stype %}

update_company_name:
  cmd.run:
    - name: |
        echo 'db.users.update({}, {$set: {company: "{{ company_name }}"}}, {multi:true})' | /opt/mongo/bin/mongo maestro --ssl --sslAllowInvalidCertificates

{% endif %}