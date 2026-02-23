{% from 'integration-bridge/inc.sls' import ib_host %}

{% if ib_host %}
/data/symphony/ib/tomcat/work/Tomcat/localhost/ROOT:
    file.directory:
        - mode : 755
        - makedirs: True
        - recurse:
            - mode

repair_tomcat_directory:
  cmd.run:
    - name: chown -R ibridge:ibridge /data/symphony/ib/tomcat
    - cwd: /
{% endif %}
