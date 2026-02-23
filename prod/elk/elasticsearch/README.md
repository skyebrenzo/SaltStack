#Changelog

#Previous Config Change

~Filter Cache Optimization (done)
- index.cache.filter.expire: 10m
- index.cache.filter.size: 30%

#Recent Changes Mar19
Release Scaling elk cluster

0. fix heapdump location (done)
  0a. -XX:HeapDumpPath

1. Update grains values (done)
  1a. add a shared stype/srole for cluster
  1b. assign master/node relationship

- Route53 update
- loadbalancer update


vi /etc/sysctl.conf (done)
- vm.swappiness=1
- net.core.somaxconn=65535
- vm.max_map_count=262144

2. allocate nodes in cluster to specific tasks
  3a. node vs. is_master
  3b. shard.re-routing logic

2 Take down node 1 then node 1

  #MONITORING #TODO

3. add elasticsearch cluster specific metrics to telegraf
  3a. Search [active, rejected, count, max]
  3b. Indexing [active, rejected, count, max]
  3c. Memory Utilization specifically from cluster
  3d. Cluster_health, Shared, Reallocations
  3e. Filter Cache metrics

4. optimize and create logstash ingestion queues for directory_elasticsearch (done)
    4a. ELK index slow elk
    4b. ELK search slow elk
    4c. ELK general

5. optimize and create logstash ingestion queues for directory_rapi nodes (done)
        5a. Rapi logs

6. Sensu Monitoring for Specific KPIs
    6a. /bin/check-es-shard-allocation-status.rb
    6b. /bin/check-es-circuit-breakers.rb
    6c. /bin/check-es-query-ratio.rb
    6d. /bin/check-es-query-count.rb

7. Capture ingress raw queries/rate/count/time metrics from rapi nodes
