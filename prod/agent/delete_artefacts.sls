{% from 'agent/inc.sls' import deploy_agent,agent_cert_pw,ceservice_cert_pw,deploy_agent %}


# Special stand-alone state to remove the agentservice and ceservice certificates
# Once this state is run, the agent high state can be run and these artefacts will be re-created


{% for file in ['agentservice.p12','ceservice.p12','agentservice-cert.pem','ceservice-cert.pem']-%}
agent_delete_keystore_{{ file |replace(".", "_") }}:
  file.absent:
    - name: /data/tomcat/certs/{{ file }}
{% endfor %}
