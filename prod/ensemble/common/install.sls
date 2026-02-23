{% from 'common/env_vars.sls' import env,pod_region,pod_defaults,pod_config,hostname,domain %}
{% if env == 'dev' %}
ensemble_common_allow_jenkins_ssh_id_rsa_pubs:
  ssh_auth.present:
    - user: centos
    - source: salt://_a_binaries/certs/jenkins/ssh_id_rsa.pub
{% endif %}
