# Jinja var import
{%
  from 'esd/logstash/vars.jinja' import
    aws_elasticsearch_endpoint,
    esd_tmp_dir,
    with context
%}

# Creates dirs that need to be available on the docker container host
check_index:
  cmd.run:
    - name: |
       cd {{ esd_tmp_dir }}/logstash
       resp=$(curl --connect-timeout 30 -XHEAD -sL 'https://{{ aws_elasticsearch_endpoint }}/logstash-esdindex*'  -w "%{http_code}")
       if [ $resp -eq 404 ]; then sed -i 's/perform_scan => false/perform_scan => true/' logstash-dynamodb.conf; fi
       cd ~
