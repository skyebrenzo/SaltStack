##========================================================================
##
## State to validate the certs deployed in the pod.
##  To add more service, just update the services
##
## To run the state
##   salt "${MINION}" state.sls infra.security.keystore.validate saltenv=prod
##  Confluence Page : URL : https://perzoinc.atlassian.net/wiki/spaces/ES/pages/147728812/ES+Security+-+Certificates+-+Deployment
##
##==========================================================================

{% from 'common/env_vars.sls' import stype,pod_name,pod_config %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}
{% set services = {'tomcat':'8443','nginx':'443','mongo' : '27017','hslave':'60010','hmaster':'50470','solr':'8883'} %}
{% set services_path = {'mongo' : 'mongodb.pem','tomcat': 'symphony_self_signed_wildcard.jks','hbase' : 'keystore',
                            'hadoop': 'keystore',
                            'solr'  : 'keystore'}%}
{% set exp_date = '2592000' %}
{% for service,port in services.items() %}
{% if stype == service or service in stype %}
infra_security_keystore_validate_service_{{ service }}:
  cmd.run:
    - name: echo "" | openssl s_client -connect localhost:{{ port }} 2>/dev/null | openssl x509 -noout -checkend {{exp_date}}

{% endif -%}
{% endfor -%}

{% for service,paths in services_path.items() %}
{% set cert_path = '/data/' + service + '/certs'%}

{% if paths == "mongodb.pem" %}

infra_security_keystore_validate_{{service}}:
  cmd.run:
    - name: openssl x509 -noout -in {{cert_path}}/{{paths}} -checkend {{exp_date}}

{% else %}

infra_security_keystore_validate_{{service}}:
  cmd.script:
    - source: salt://scripts/keystore_validate.sh
    - name: keystore_validate.sh -p {{ keystore_pw }} -k {{cert_path}}/{{paths}}


{% endif -%}
{% endfor -%}
infra_security_keystore_validate_service_elb:
  cmd.run:
    - name: openssl s_client -connect {{vanity_name}}.symphony.com:443 2>/dev/null | openssl x509 -noout -issuer -subject -dates
