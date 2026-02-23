
{% set jenkins_url = salt['pillar.get']('jenkins:url')  %}
{% set jenkins_api_token = salt['pillar.get']('jenkins:user:prod-salt:api_token')  %}

{% for job in pillar['jenkins']['sfe_jobs'] %}

enable_jenkins_{{ job }}:
  cmd.run:
    - name: curl -sS -X POST  {{ jenkins_url }}/job/{{ job }}/disable --user prod-salt:{{ jenkins_api_token }}

{% endfor %}
