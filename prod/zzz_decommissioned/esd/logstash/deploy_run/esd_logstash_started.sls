# State to start the ES Dashboard services - the whole application itself.
#

# Jinja var import
{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir,
    with context
%}

esd-logstash-started:
  cmd.run:
    - name: |
        cd {{ esd_tmp_dir }}/logstash
        cat logstash-dynamodb.conf
        cat logstash-logs.conf
        #yum -y install ntp
        #service ntp start
        #sleep 5s
        docker-compose up -d
