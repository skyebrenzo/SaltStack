# Usage:
# salt $MINION state.sls certs.external.tomcat_deploy saltenv=$SALTENV

{% from 'common/env_vars.sls' import pod_name,pod_config,stype_list,env %}

{% if 'tomcat' in stype_list %}

include:
  - tomcat.config_certs_vault

{% endif %}
