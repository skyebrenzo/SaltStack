
include:
  - elk.elasticsearch.uninstall
  - elk.logstash.uninstall
  - elk.kibana.uninstall
  - nginx.uninstall
  - symphony.uninstall
  - wenger.uninstall
  - tomcat.uninstall
  - kafka.uninstall
  - solr.uninstall
  - hadoop.uninstall
  - mongo.uninstall
  - zk.uninstall

clean_yum_packages:
  cmd.run:
    - name: yum clean all

remove_symphonys_remaining_packages:
  cmd.run:
    - name: PACKAGES=`yum list installed | grep symphony | awk '{ print $1 }'` && for i in $PACKAGES; do yum remove -y $i; done
    - require:
      - clean_yum_packages
