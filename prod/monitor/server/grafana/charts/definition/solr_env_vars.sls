{#  -#}



{% set dashboard = { "type": "solr", "title": "- Solr Metrics", "id": "null", "version": "null", "description": "Solr Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/ and jolokia_agent_url =~ /solr/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Process", "Cache Metrics", "Solr Request Metrics", "Solr Document Metrics", "JVM Heap Metrics", "JVM GC Metrics", "System Disk Metrics", "Network Stats", "System Base Metrics" ] } -%}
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
                                                 [{ "field": "solr_num_threads", "alias": "num of threads", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Memory": [{
                                              "measurement": "procstat",
                                              "unit": "decbytes",
                                              "select":
                                                 [{ "field": "solr_memory_rss", "alias": "mem rss", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "solr_memory_vms", "alias": "mem vms", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "CPU": [{
                                               "measurement": "procstat",
                                               "unit": "ms",
                                               "select":
                                                  [{ "field": "solr_cpu_time_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "solr_cpu_time_guest", "alias": "guest", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "Cache Metrics":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 3,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Document Cache": [{
                                          "measurement": "solr.jolokia",
                                          "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                          "unit": "short",
                                          "select":
                                                [{ "field": "solr_directory_documentCache_evictions", "alias": "directory_evictions", "category": [{ "params": "\"3\"","type":"top"}]},
                                                 { "field": "solr_directory_documentCache_inserts", "alias": "directory_inserts", "category": [{ "params": "\"3\"","type":"top"}]},
                                                 { "field": "solr_directory_documentCache_lookups", "alias": "directory_lookups", "category": [{ "params": "\"3\"","type":"top"}]},
                                                 { "field": "solr_room_documentCache_evictions", "alias": "room_evictions", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_room_documentCache_inserts", "alias": "room_inserts", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_room_documentCache_lookups", "alias": "room_lookups", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_documentCache_evictions", "alias": "socialmessage_evictions", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_documentCache_inserts", "alias": "socialmessage_inserts", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_documentCache_lookups", "alias": "socialmessage_lookups", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "Query Result Cache": [{
                                           "measurement": "solr.jolokia",
                                           "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                           "unit": "short",
                                           "select":
                                                [{ "field": "solr_directory_queryResultCache_evictions", "alias": "directory_evictions", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_directory_queryResultCache_inserts", "alias": "directory_inserts", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_directory_queryResultCache_lookups", "alias": "directory_lookups", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_room_queryResultCache_evictions", "alias": "room_evictions", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_room_queryResultCache_inserts", "alias": "room_inserts", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_room_queryResultCache_lookups", "alias": "room_lookups", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_queryResultCache_evictions", "alias": "socialmessage_evictions", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_queryResultCache_inserts", "alias": "socialmessage_inserts", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "solr_socialmessage_queryResultCache_lookups", "alias": "socialmessage_lookups", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Find Value Cache": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "solr_directory_fieldValueCache_evictions", "alias": "directory_evictions", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_directory_fieldValueCache_inserts", "alias": "directory_inserts", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_directory_fieldValueCache_lookups", "alias": "directory_lookups", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_fieldValueCache_evictions", "alias": "room_evictions", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_fieldValueCache_inserts", "alias": "room_inserts", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_fieldValueCache_lookups", "alias": "room_lookups", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_fieldValueCache_evictions", "alias": "socialmessage_evictions", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_fieldValueCache_inserts", "alias": "socialmessage_inserts", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_fieldValueCache_lookups", "alias": "socialmessage_lookups", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                                "Filter Cache": [{
                                                   "measurement": "solr.jolokia",
                                                   "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                                   "unit": "short",
                                                   "select":
                                                        [{ "field": "solr_directory_filterCache_evictions", "alias": "directory_evictions", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_directory_filterCache_inserts", "alias": "directory_inserts", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_directory_filterCache_lookups", "alias": "directory_lookups", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_room_filterCache_evictions", "alias": "room_evictions", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_room_filterCache_inserts", "alias": "room_inserts", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_room_filterCache_lookups", "alias": "room_lookups", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_socialmessage_filterCache_evictions", "alias": "socialmessage_evictions", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_socialmessage_filterCache_inserts", "alias": "socialmessage_inserts", "category": [{ "params": "","type":"max"}]},
                                                         { "field": "solr_socialmessage_filterCache_lookups", "alias": "socialmessage_lookups", "category": [{ "params": "","type":"max"}]}],
                                                   "groupby":
                                                         [{ "params": "$interval", "type": "time" },
                                                          { "params": "host", "type": "tag" },
                                                          { "params": "null", "type": "fill" }]
                                                    }]
 }
                                      },

                                "Solr Request Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 401,
                                     "span": 3,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Request Total": [{
                                              "measurement": "solr.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                              "unit": "decbytes",
                                              "select":
                                                    [{ "field": "solr_directory_requests", "alias": "directory_requests", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_requests", "alias": "room_requests", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_requests", "alias": "socialmessage_requests", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Request Error/Timeout": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "solr_directory_errors", "alias": "directory_errors", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_directory_timeouts", "alias": "directory_timeouts", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_errors", "alias": "room_errors", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_timeouts", "alias": "room_timeouts", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_errors", "alias": "socialmessage_errors", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_timeouts", "alias": "socialmessage_timeouts", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Request Rate": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                               "unit": "short",
                                               "select":
                                                     [{ "field": "solr_directory_avgRequestsPerSecond", "alias": "directory_req_per_sec", "category": [{ "params": "","type":"max"}]},
                                                      { "field": "solr_room_avgRequestsPerSecond", "alias": "room_req_per_sec", "category": [{ "params": "","type":"max"}]},
                                                      { "field": "solr_socialmessage_avgRequestsPerSecond", "alias": "socialmessage_req_per_sec", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                 }],
                                            "Request Latency": [{
                                                "measurement": "solr.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                                "unit": "short",
                                                "select":
                                                      [{ "field": "solr_directory_avgTimePerRequest", "alias": "directory_time_per_req", "category": [{ "params": "","type":"max"}]},
                                                       { "field": "solr_room_avgTimePerRequest", "alias": "room_time_per_req", "category": [{ "params": "","type":"max"}]},
                                                       { "field": "solr_socialmessage_avgTimePerRequest", "alias": "socialmessage_time_per_req", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                      [{ "params": "$interval", "type": "time" },
                                                       { "params": "host", "type": "tag" },
                                                       { "params": "null", "type": "fill" }]
                                                  }]
                                             }
                                          },
                                "Solr Document Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 451,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Document Count": [{
                                              "measurement": "solr.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                              "unit": "decbytes",
                                              "select":
                                                    [{ "field": "solr_directory_numDocs", "alias": "directory_count", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_directory_maxDoc", "alias": "directory_max", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_numDocs", "alias": "room_count", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_maxDoc", "alias": "room_max", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_numDocs", "alias": "socialmessage_count", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_maxDoc", "alias": "socialmessage_max", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Warmup": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "solr_directory_warmupTime", "alias": "directory_warmup", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_room_warmupTime", "alias": "room_warmup", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "solr_socialmessage_warmupTime", "alias": "socialmessage_warmup", "category": [{ "params": "","type":"max"}]}],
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
                                              "measurement": "solr.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                              "unit": "decbytes",
                                              "select":
                                                    [{ "field": "jvm_heap_memory_usage", "alias": "max", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Eden Space": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                               "unit": "decbytes",
                                               "select":
                                                    [{ "field": "jvm_eden", "alias": "max", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Survivor Space": [{
                                                "measurement": "solr.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                                "unit": "decbytes",
                                                "select":
                                                    [{ "field": "jvm_survivor", "alias": "max", "category": [{ "params": "","type":"max"}]}],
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
                                              "measurement": "solr.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
                                              "unit": "ms",
                                              "select":
                                                    [{ "field": "jvm_full_gc_time", "alias": "GC Time", "category": [{"params":"","type":"max"},{"params":"","type":"difference"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Full GC": [{
                                               "measurement": "solr.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/solr/" }],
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



