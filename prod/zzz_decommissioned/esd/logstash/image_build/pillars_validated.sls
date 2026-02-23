{%
  from 'esd/logstash/vars.jinja' import
    esd_logstash_version
    with context
%}

{% if esd_logstash_version is not defined or esd_logstash_version == '' %}

esd-logstash-pillars-validated:
  cmd.run:
    - name: |
        echo "Unable to get required values from pillars: esd_logstash_version."
        exit 1

{% else %}

esd-logstash-pillars-validated:
  cmd.run:
    - name: echo "Found all required values from pillars."

{% endif %}
