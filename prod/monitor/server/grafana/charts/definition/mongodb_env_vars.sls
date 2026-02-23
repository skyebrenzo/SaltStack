{#  -#}



{% set dashboard = { "type": "mongodb", "title": "- MongoDB Metrics", "id": "null", "version": "null", "description": "MongoDB Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES FROM \\\"mongodb\\\" WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Process", "MongoDB Operation Info", "Net Stats", "Mongo Stats", "System Disk Metrics", "System Base Metrics" ] } -%}
{% set panel = { "tag": [{"key": "client","operator": "=~","value":"/^$client$/"},
                         {"key": "group","operator": "=~", "value":"/^$group$/"},
                         {"key": "env","operator": "=~", "value":"/^$env$/"},
                         {"key": "instanceCount", "operator": "=~", "value": "/^$instance$/"},
                         {"key": "type", "operator": "=~", "value": "/^$type$/"},
                         {"key": "logicalRegion", "operator": "=~", "value": "/^$logicalRegion$/"},
                         {"key": "host", "operator": "=~", "value": "/^$host_name$/"}],
                "rowTitles": { "Process":
                                   {"datasource": "telegraf",
                                    "panelId": 301,
                                    "span": 4,
                                    "alias": "$tag_host $col",
                                    "panelTitles" :
                                          { "Threads": [{
                                              "measurement": "procstat",
                                              "unit": "short",
                                              "select":
                                                 [{ "field": "mongod_num_threads", "alias": "num of threads", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Memory": [{
                                              "measurement": "procstat",
                                              "unit": "decbytes",
                                              "select":
                                                 [{ "field": "mongod_memory_rss", "alias": "mem rss", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "mongod_memory_vms", "alias": "mem vms", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "CPU": [{
                                               "measurement": "procstat",
                                               "unit": "ms",
                                               "select":
                                                  [{ "field": "mongod_cpu_time_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "mongod_cpu_time_guest", "alias": "guest", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "MongoDB Operation Info":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 6,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Operation Counters": [{
                                          "measurement": "mongodb",
                                          "unit": "short",
                                          "select":
                                                [{ "field": "commands_per_sec", "alias": "commands_per_sec", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "deletes_per_sec", "alias": "deletes_per_sec", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "getmores_per_sec", "alias": "getmores_per_sec", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "inserts_per_sec", "alias": "inserts_per_sec", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "queries_per_sec", "alias": "queries_per_sec", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "updates_per_sec", "alias": "updates_per_sec", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "Active/Queued Operations": [{
                                           "measurement": "mongodb",
                                           "unit": "short",
                                           "select":
                                                [{ "field": "active_reads", "alias": "active_reads", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "active_writes", "alias": "active_writes", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "queued_reads", "alias": "queued_reads", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "queued_writes", "alias": "queued_writes", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }]
                                          }
                                      },
                                "Net Stats":
                                    {"datasource": "telegraf",
                                     "panelId": 401,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Flushes/Faults": [{
                                              "measurement": "mongodb",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "page_faults_per_sec", "alias": "Pages Faults/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "flushes_per_sec", "alias": "Flushes/Sec", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Network Activity": [{
                                               "measurement": "mongodb",
                                               "unit": "Bps",
                                               "select":
                                                    [{ "field": "net_in_bytes", "alias": "In", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "net_out_bytes", "alias": "Out", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "TTL Activity": [{
                                               "measurement": "mongodb",
                                               "unit": "short",
                                               "select":
                                                     [{ "field": "ttl_deletes_per_sec", "alias": "TTL Deletes/Sec", "category": [{ "params": "","type":"max"}]},
                                                      { "field": "ttl_passes_per_sec", "alias": "TTL Passes/Sec", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                 }]
                                             }
                                          },
                                "Mongo Stats":
                                    {"datasource": "telegraf",
                                     "panelId": 451,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Block Info": [{
                                              "measurement": "mongodb",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "resident_megabytes", "alias": "resident", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "mapped_megabytes", "alias": "mapped", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "non-mapped_megabytes", "alias": "non-mapped", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "vsize_megabytes", "alias": "vsize", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Replication Counters": [{
                                               "measurement": "mongodb",
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "repl_commands_per_sec", "alias": "Repl Commands/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "repl_deletes_per_sec", "alias": "Repl Deletes/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "repl_getmores_per_sec", "alias": "Repl GetMore/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "repl_inserts_per_sec", "alias": "Repl Inserts/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "repl_queries_per_sec", "alias": "Repl Queries/Sec", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "repl_updates_per_sec", "alias": "Repl Updates/Sec", "category": [{ "params": "","type":"max"}]},],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                            "System Disk Metrics":
                                {"datasource": "telegraf",
                                 "panelId": 801,
                                 "span": 6,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Disk Usage": [{
                                          "measurement": "disk",
                                          "unit": "percent",
                                          "select":
                                                [{ "field": "used_percent", "alias": "disk % used", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "path", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "Disk IO": [{
                                           "measurement": "diskio",
                                           "unit": "Bps",
                                           "select":
                                                [{ "field": "read_bytes", "alias": "reads", "category": [{ "params": "","type":"max"},{ "params":"","type":"difference"}]},
                                                 { "field": "write_bytes", "alias": "writes", "category": [{ "params": "","type":"max"},{ "params":"","type":"difference"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }]
                                        }
                                      },
                                "System Base Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 901,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Memory": [{
                                              "measurement": "mem",
                                              "unit": "percent",
                                              "select":
                                                    [{ "field": "used_percent", "alias": "%used", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "CPU": [{
                                               "measurement": "cpu",
                                               "unit": "percent",
                                               "select":
                                                    [{ "field": "usage_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "usage_user", "alias": "user", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Load": [{
                                                "measurement": "system",
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "load1", "alias": "1 min", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "load15", "alias": "15 min", "category": [{ "params": "","type":"max"}]}],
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



