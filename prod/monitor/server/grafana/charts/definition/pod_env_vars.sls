{#  -#}



{% set dashboard = { "type": "pod", "title": "- Pod Metrics", "id": "null", "version": "null", "description": "Pod Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "App Layer", "Persistence Layer", "Controller/Search Apps", "Misc Apps" ] } -%}
{% set panel = { "tag": [{"key": "client","operator": "=~","value":"/^$client$/"},
                         {"key": "group","operator": "=~", "value":"/^$group$/"},
                         {"key": "env","operator": "=~", "value":"/^$env$/"},
                         {"key": "instanceCount", "operator": "=~", "value": "/^$instance$/"},
                         {"key": "type", "operator": "=~", "value": "/^$type$/"},
                         {"key": "logicalRegion", "operator": "=~", "value": "/^$logicalRegion$/"},
                         {"key": "host", "operator": "=~", "value": "/^$host_name$/"}],
                "rowTitles": { "App Layer":
                                   {"datasource": "telegraf",
                                    "panelId": 301,
                                    "span": 4,
                                    "alias": "$tag_host $col",
                                    "panelTitles" :
                                          { "Tomcat": [{
                                              "links": [{
                                                           "dashUri": "db/tomcat-metrics",
                                                           "dashboard": "- Tomcat Metrics",
                                                           "includeVars": true,
                                                           "keepTime": true,
                                                           "targetBlank": true,
                                                           "title": "- Tomcat Metrics",
                                                           "type": "dashboard"
                                                          }],
                                              "measurement": "jolokia.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "tomcat_connection_count", "alias": "connection count", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Nginx": [{
                                            "links": [{
                                                          "dashUri": "db/nginx-metrics",
                                                          "dashboard": "- Nginx Metrics",
                                                          "includeVars": true,
                                                          "keepTime": true,
                                                          "targetBlank": true,
                                                          "title": "- Nginx Metrics",
                                                          "type": "dashboard"
                                                        }],
                                              "measurement": "nginx",
                                              "unit": "short",
                                              "select":
                                                 [{ "field": "accepts", "alias": "accepts", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "handled", "alias": "handled", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "requests", "alias": "requests", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Hazelcast": [{
                                                "links": [{
                                                            "dashUri": "db/hazelcast-metrics",
                                                            "dashboard": "- HazelCast Metrics",
                                                            "includeVars": true,
                                                            "keepTime": true,
                                                            "targetBlank": true,
                                                            "title": "- HazelCast Metrics",
                                                            "type": "dashboard"
                                                          }],
                                                "measurement": "jolokia.jolokia",
                                                "unit": "short",
                                                "select":
                                                  [{ "field": "CacheGets", "alias": "Aggregate CacheGets", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "CachePuts", "alias": "Aggregate CachePuts", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "Persistence Layer":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 4,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Hadoop": [{
                                          "links": [{
                                                      "dashUri": "db/hadoop-metrics",
                                                      "dashboard": "- Hadoop Metrics",
                                                      "includeVars": true,
                                                      "keepTime": true,
                                                      "targetBlank": true,
                                                      "title": "- Hadoop Metrics",
                                                      "type": "dashboard"
                                                    }],
                                          "measurement": "hadoop.jolokia",
                                          "unit": "short",
                                               "select":
                                                    [{ "field": "hadoop_CorruptBlocks", "alias": "CorruptBlocks", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "hadoop_MissingBlocks", "alias": "MissingBlocks", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                        "Hbase": [{
                                          "links": [{
                                                      "dashUri": "db/hbase-metrics",
                                                      "dashboard": "- Hbase-Metrics",
                                                      "includeVars": true,
                                                      "keepTime": true,
                                                      "targetBlank": true,
                                                      "title": "- Hbase-Metrics",
                                                      "type": "dashboard"
                                                      }],
                                          "measurement": "hbaseregionserver.jolokia",
                                          "unit": "short",
                                          "select":
                                               [{ "field": "hbase_regionserver_totalRequestCount", "alias": "totalRequestCount", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                         }],
                                      "MongoDB": [{
                                        "links": [{
                                                    "dashUri": "db/mongodb-metrics",
                                                    "dashboard": "- MongoDB Metrics",
                                                    "includeVars": true,
                                                    "keepTime": true,
                                                    "targetBlank": true,
                                                    "title": "- MongoDB Metrics",
                                                    "type": "dashboard"
                                                    }],
                                         "measurement": "mongodb",
                                         "unit": "short",
                                         "select":
                                               [{ "field": "repl_commands_per_sec", "alias": "Repl Commands/Sec", "category": [{ "params": "","type":"max"}]},
                                                { "field": "repl_deletes_per_sec", "alias": "Repl Deletes/Sec", "category": [{ "params": "","type":"max"}]},
                                                { "field": "repl_getmores_per_sec", "alias": "Repl GetMore/Sec", "category": [{ "params": "","type":"max"}]},
                                                { "field": "repl_inserts_per_sec", "alias": "Repl Inserts/Sec", "category": [{ "params": "","type":"max"}]},
                                                { "field": "repl_queries_per_sec", "alias": "Repl Queries/Sec", "category": [{ "params": "","type":"max"}]},
                                                { "field": "repl_updates_per_sec", "alias": "Repl Updates/Sec", "category": [{ "params": "","type":"max"}]}],
                                         "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                           }]
                                        }
                                      },
                                "Controller/Search Apps":
                                    {"datasource": "telegraf",
                                     "panelId": 401,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Zookeeper": [{
                                              "links": [{
                                                            "dashUri": "db/hbase-metrics",
                                                            "dashboard": "- Zookeeper Metrics",
                                                            "includeVars": true,
                                                            "keepTime": true,
                                                            "targetBlank": true,
                                                            "title": "-Zookeeper Metrics",
                                                            "type": "dashboard"
                                                          }],
                                              "measurement": "zookeeper",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "znode_count", "alias": "znode count", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Solr": [{
                                              "links": [{
                                                            "dashUri": "db/solr-metrics",
                                                            "dashboard": "- Solr-Metrics",
                                                            "includeVars": true,
                                                            "keepTime": true,
                                                            "targetBlank": true,
                                                            "title": "-Solr Metrics",
                                                            "type": "dashboard"
                                                          }],
                                               "measurement": "solr.jolokia",
                                               "unit": "short",
                                               "select":
                                                     [{ "field": "solr_directory_avgTimePerRequest", "alias": "directory_time_per_req", "category": [{ "params": "","type":"max"}]},
                                                      { "field": "solr_room_avgTimePerRequest", "alias": "room_time_per_req", "category": [{ "params": "","type":"max"}]},
                                                      { "field": "solr_socialmessage_avgTimePerRequest", "alias": "socialmessage_time_per_req", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                 }],
                                            "Elasticsearch": [{
                                              "links": [{
                                                             "dashUri": "db/elasticsearch-metrics",
                                                             "dashboard": "- Elasticsearch Metrics",
                                                             "includeVars": true,
                                                             "keepTime": true,
                                                             "targetBlank": true,
                                                             "title": "- Elasticsearch Metrics",
                                                             "type": "dashboard"
                                                        }],
                                               "measurement": "elasticsearch_http",
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "current_open", "alias": "open connections", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Misc Apps":
                                    {"datasource": "telegraf",
                                     "panelId": 451,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Xpod": [{
                                              "links": [{
                                                            "dashUri": "db/xpod-metrics",
                                                            "dashboard": "- Xpod Metrics",
                                                            "includeVars": true,
                                                            "keepTime": true,
                                                            "targetBlank": true,
                                                            "title": "- Xpod Metrics",
                                                            "type": "dashboard"
                                                        }],
                                              "measurement": "xpod-client.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "xpod_retry_count", "alias": "retry count", "category": [{ "params": "","type":"last"}]},
                                                     { "field": "xpod_cb_retry_count", "alias": "directory_inserts", "category": [{ "params": "","type":"last"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Hbase Replication": [{
                                               "links": [{
                                                             "dashUri": "db/hbase-metrics",
                                                             "dashboard": "- Hbase-Replication-Metrics",
                                                             "includeVars": true,
                                                             "keepTime": true,
                                                             "targetBlank": true,
                                                             "title": "- Hbase-Replication-Metrics",
                                                             "type": "dashboard"
                                                           }],
                                               "measurement": "hbaseregionserver.jolokia",
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_hlogFileCount", "alias": "hlog count", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "hbase_regionserver_storeFileCount", "alias": "store file count", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Host": [{
                                               "links": [{
                                                             "dashUri": "db/host-metrics",
                                                             "dashboard": "- Host Metrics",
                                                             "includeVars": true,
                                                             "keepTime": true,
                                                             "targetBlank": true,
                                                             "title": "- Host Metrics",
                                                             "type": "dashboard"
                                                           }],
                                               "measurement": "system",
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "load15", "alias": "load 15", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          }
                                       }
                                    }
                                  -%}



