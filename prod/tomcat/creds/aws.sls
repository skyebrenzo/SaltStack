{% from 'common/env_vars.sls' import env,stype,cloud_provider,
                                     pod_defaults,pod_config %}

{% if stype == 'tomcat' or 'tomcat' in stype %} #{
{% if cloud_provider == 'aws' %} #{

tomcat_creds_aws:
  cmd.run:
    - name: "echo cloud provider: {{ cloud_provider }}"

{% endif %} #} # if cloud_provider
{% endif %} #} # if stype
