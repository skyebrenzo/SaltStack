{#  -#}



{% set dashboard = { "type": "hbase", "title": "- Hbase Metrics", "id": "null", "version": "null", "description": "Hbase Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/ and jolokia_agent_url=~ /hbaseregionserver/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Process", "Hbase Master", "Region Server Metrics", "Region Server Block Cache Metrics", "Region Server File Metrics", "Region Server Request Metrics", "Queue and Slow Ops Metrics", "Region Server Other Metrics", "System Disk Metrics", "Network Stats", "System Base Metrics" ] } -%}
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
                                                 [{ "field": "hbaseregionserver_num_threads", "alias": "num of threads", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Memory": [{
                                              "measurement": "procstat",
                                              "unit": "decbytes",
                                              "select":
                                                 [{ "field": "hbaseregionserver_memory_rss", "alias": "mem rss", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbaseregionserver_memory_vms", "alias": "mem vms", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "CPU": [{
                                               "measurement": "procstat",
                                               "unit": "ms",
                                               "select":
                                                  [{ "field": "hbaseregionserver_cpu_time_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "hbaseregionserver_cpu_time_guest", "alias": "guest", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "Hbase Master":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 6,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Hbase Region Servers Info": [{
                                          "measurement": "hbasemaster.jolokia",
                                          "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbasemaster/" }],
                                          "unit": "short",
                                          "select":
                                                [{ "field": "hbase_master_numRegionServers", "alias": "numRegionServers", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "hbase_master_numDeadRegionServers", "alias": "numDeadRegionServers", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "Hbase RIT Info": [{
                                           "measurement": "hbasemaster.jolokia",
                                           "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbasemaster/" }],
                                           "unit": "short",
                                           "select":
                                                [{ "field": "hbase_master_ritCount", "alias": "ritCount", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "hbase_master_ritCountOverThreshold", "alias": "ritCountOverThreshold", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "hbase_master_ritOldestAge", "alias": "ritOldestAge", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }]
                                         }
                                      },

                                "Region Server Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 401,
                                     "span": 3,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Num Calls": [{
                                              "measurement": "hbaseregionserver.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "hbase_regionserver_numCallsInGeneralQueue", "alias": "numCallsInGeneralQueue", "category": [{ "params": "","type":"max"}]},
                                                    { "field": "hbase_regionserver_numCallsInPriorityQueue", "alias": "numCallsInPriorityQueue", "category": [{ "params": "","type":"max"}]},
                                                    { "field": "hbase_regionserver_numCallsInReplicationQueue", "alias": "numCallsInReplicationQueue", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Authentication Metrics": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_authenticationFailures", "alias": "auth failures", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "hbase_regionserver_authenticationSuccesses", "alias": "auth Success", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Num Active Handlers": [{
                                                "measurement": "hbaseregionserver.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "hbase_regionserver_numActiveHandler", "alias": "numActiveHandler", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Num Open connections": [{
                                                "measurement": "hbaseregionserver.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "hbase_regionserver_numOpenConnections)", "alias": "numOpenConnections", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Region Server Block Cache Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 451,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Block Cache Miss Count": [{
                                              "measurement": "hbaseregionserver.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                              "unit": "decbytes",
                                              "select":
                                                    [{ "field": "hbase_regionserver_blockCacheMissCount", "alias": "blockCacheMissCount", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Block Cache Hit Count": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "decbytes",
                                               "select":
                                                    [{ "field": "hbase_regionserver_blockCacheHitCount", "alias": "blockCacheHitCount", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Block Cache Express HitPercent": [{
                                                "measurement": "hbaseregionserver.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "hbase_regionserver_blockCacheExpressHitPercent", "alias": "blockCacheExpressHitPercent", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Region Server File Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 501,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "hlog File Count": [{
                                              "measurement": "hbaseregionserver.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "hbase_regionserver_hlogFileCount", "alias": "hlogFileCount", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Files Local": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_percentFilesLocal", "alias": "percentFilesLocal", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Store File Info": [{
                                                "measurement": "hbaseregionserver.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                                "unit": "decbytes",
                                                "select":
                                                    [{ "field": "hbase_regionserver_storeFileCount", "alias": "storeFileCount", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "hbase_regionserver_storeFileSize", "alias": "storeFileSize", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Region Server Request Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 551,
                                     "span": 3,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Read Request Count": [{
                                              "measurement": "hbaseregionserver.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "hbase_regionserver_readRequestCount", "alias": "readRequestCount", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Total Request Count": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_totalRequestCount", "alias": "totalRequestCount", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Write Request Count": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_writeRequestCount", "alias": "writeRequestCount", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Updates Blocked Time": [{
                                               "measurement": "hbaseregionserver.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "hbase_regionserver_updatesBlockedTime", "alias": "updatesBlockedTime", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                          }
                                },
                             "Queue and Slow Ops Metrics":
                                 {"datasource": "telegraf",
                                  "panelId": 601,
                                  "span": 6,
                                  "alias": "$tag_host $col",
                                  "panelTitles" :
                                       { "Slow Ops Metrics": [{
                                           "measurement": "hbaseregionserver.jolokia",
                                           "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                           "unit": "short",
                                           "select":
                                                 [{ "field": "hbase_regionserver_slowAppendCount", "alias": "slowAppendCount", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbase_regionserver_slowDeleteCount", "alias": "slowDeleteCount", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbase_regionserver_slowGetCount", "alias": "slowGetCount", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbase_regionserver_slowIncrementCount", "alias": "slowIncrementCount", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbase_regionserver_slowPutCount", "alias": "slowPutCount", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                             }],
                                         "Queue Metrics": [{
                                            "measurement": "hbaseregionserver.jolokia",
                                            "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                            "unit": "short",
                                            "select":
                                                 [{ "field": "hbase_regionserver_compactionQueueLength", "alias": "compactionQueueLength", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "hbase_regionserver_flushQueueLength", "alias": "flushQueueLength", "category": [{ "params": "","type":"max"}]}],
                                            "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                             }]
                                          }
                                       },
                       "Region Server Other Metrics":
                           {"datasource": "telegraf",
                            "panelId": 651,
                            "span": 4,
                            "alias": "$tag_host $col",
                            "panelTitles" :
                                 { "Split Success Count": [{
                                     "measurement": "hbaseregionserver.jolokia",
                                     "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                     "unit": "short",
                                     "select":
                                           [{ "field": "hbase_regionserver_splitSuccessCounnt", "alias": "splitSuccessCounnt", "category": [{ "params": "","type":"max"}]}],
                                     "groupby":
                                           [{ "params": "$interval", "type": "time" },
                                            { "params": "host", "type": "tag" },
                                            { "params": "null", "type": "fill" }]
                                       }],
                                   "Files Local": [{
                                      "measurement": "hbaseregionserver.jolokia",
                                      "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                      "unit": "short",
                                      "select":
                                           [{ "field": "hbase_regionserver_regionCount", "alias": "regionCount", "category": [{ "params": "","type":"max"}]}],
                                      "groupby":
                                            [{ "params": "$interval", "type": "time" },
                                             { "params": "host", "type": "tag" },
                                             { "params": "null", "type": "fill" }]
                                       }],
                                   "Store File Info": [{
                                       "measurement": "hbaseregionserver.jolokia",
                                       "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/hbaseregionserver/" }],
                                       "unit": "short",
                                       "select":
                                           [{ "field": "hbase_regionserver_mutationsWithoutWALCount", "alias": "mutationsWithoutWALCount", "category": [{ "params": "","type":"max"}]}],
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



