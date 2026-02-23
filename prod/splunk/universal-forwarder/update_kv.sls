{% from 'common/cloud_vars.sls' import fqdn,cloud_provider,cloud_region,cloud_availability_zone %}
{% from 'common/env_vars.sls' import env,pod_name,stype %}

event_splunk_uf_install:
  event.send:
    - name: splunk/uf_install
    - data:
        env: {{ env }}
        host: {{ fqdn }}
        pod_name: {{ pod_name }}
        cloud_provider: {{ cloud_provider }}
        cloud_region: {{ cloud_region }}
        cloud_availability_zone: {{ cloud_availability_zone }}
        stype: {{ stype | json }}
