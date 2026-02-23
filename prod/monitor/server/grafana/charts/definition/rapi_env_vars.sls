{#  -#}



{% set dashboard = { "type": "rapi", "title": "- Directory Metrics", "id": "null", "version": "null", "description": "Dir RAPI Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/ and jolokia_name =~ /rapi/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/and instanceCount =~ /^$instance$/ and jolokia_name =~ /rapi/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Process", "JVM Heap Metrics", "JVM GC Metrics", "System Disk Metrics", "Network Stats", "System Base Metrics" ] } -%}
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
                                                 [{ "field": "rapi_num_threads", "alias": "num of threads", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Memory": [{
                                              "measurement": "procstat",
                                              "unit": "decbytes",
                                              "select":
                                                 [{ "field": "rapi_memory_rss", "alias": "mem rss", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "rapi_memory_vms", "alias": "mem vms", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "CPU": [{
                                               "measurement": "procstat",
                                               "unit": "ms",
                                               "select":
                                                  [{ "field": "rapi_cpu_time_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "rapi_cpu_time_guest", "alias": "guest", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                                "JVM Heap Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 701,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Heap Memory": [{
                                              "measurement": "jolokia",
                                              "unit": "decbytes",
                                              "extratag": [{ "key":"jolokia_name", "operator": "=", "value": "rapi" }],
                                              "select":
                                                    [{ "field": "jvm_heap_memory_usage_used", "alias": "used", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "jvm_heap_memory_usage_max", "alias": "max", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Eden Space": [{
                                               "measurement": "jolokia",
                                               "unit": "decbytes",
                                               "extratag": [{ "key":"jolokia_name", "operator": "=", "value": "rapi" }],
                                               "select":
                                                    [{ "field": "jvm_eden_used", "alias": "used", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "jvm_eden_max", "alias": "max", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Survivor Space": [{
                                                "measurement": "jolokia",
                                                "unit": "decbytes",
                                                "extratag": [{ "key":"jolokia_name", "operator": "=", "value": "rapi" }],
                                                "select":
                                                    [{ "field": "jvm_survivor_used", "alias": "used", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "jvm_survivor_max", "alias": "max", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "JVM GC Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 751,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "GC Time": [{
                                              "measurement": "jolokia",
                                              "extratag": [{ "key":"jolokia_name", "operator": "=", "value": "rapi" }],
                                              "unit": "ms",
                                              "select":
                                                    [{ "field": "jvm_full_gc_time", "alias": "GC Time", "category": [{"params":"","type":"max"},{"params":"","type":"difference"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Full GC": [{
                                               "measurement": "jolokia",
                                               "extratag": [{ "key":"jolokia_name", "operator": "=", "value": "rapi" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "jvm_full_gc_count", "alias": "full GC", "category": [{ "params": "","type":"max"}]}],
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
                                "Network Stats":
                                    {"datasource": "telegraf",
                                     "panelId": 851,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Network Activity": [{
                                              "measurement": "net",
                                              "unit": "Bps",
                                              "select":
                                                    [{ "field": "packets_sent", "alias": "sent", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]},
                                                     { "field": "packets_recv", "alias": "recv", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Network Errors": [{
                                               "measurement": "net",
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "drop_in", "alias": "Net Drop In", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]},
                                                     { "field": "drop_out", "alias": "Net Drop Out", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]},
                                                     { "field": "err_in", "alias": "Net Err In", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]},
                                                     { "field": "err_out", "alias": "Net Err Out", "category": [{ "params": "","type":"last"},{ "params":"\"10s\"","type":"derivative"}]}],
                                               "groupby":
                                                     [{ "params": "10m", "type": "time" },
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



