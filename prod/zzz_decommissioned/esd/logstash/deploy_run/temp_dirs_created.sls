# Jinja var import
{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir,
    with context
%}

# Creates dirs that need to be available on the docker container host
temp-dirs-created:
  cmd.run:
    - name: |
        mkdir -vp {{ esd_tmp_dir }}/logstash
        mkdir -vp {{ esd_tmp_dir }}/logstash/esd_logs
