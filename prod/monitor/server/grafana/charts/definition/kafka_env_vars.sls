{#  -#}



{% set dashboard = { "type": "kafka", "title": "- Kafka Metrics", "id": "null", "version": "null", "description": "Kafka Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/ and jolokia_agent_url=~ /kafka/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Process", "All Topics", "Kafka Controller Metrics", "Controller Stats", "Request Metrics", "Replica Manager Metrics", "ISR Shrink/Expand", "System Disk Metrics", "Network Stats", "System Base Metrics", "Per Topic Stats 1", "Per Topic Stats 2", "Per Topic Stats 3", "Misc" ] } -%}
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
                                                 [{ "field": "kafka_num_threads", "alias": "num of threads", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Memory": [{
                                              "measurement": "procstat",
                                              "unit": "decbytes",
                                              "select":
                                                 [{ "field": "kafka_memory_rss", "alias": "mem rss", "category": [{ "params": "","type":"max"}]},
                                                  { "field": "kafka_memory_vms", "alias": "mem vms", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "CPU": [{
                                               "measurement": "procstat",
                                               "unit": "ms",
                                               "select":
                                                  [{ "field": "kafka_cpu_time_system", "alias": "system", "category": [{ "params": "","type":"max"}]},
                                                   { "field": "kafka_cpu_time_guest", "alias": "guest", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "All Topics":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 6,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "AllTopics_Messages_IN_PerSec": [{
                                          "measurement": "kafka.jolokia",
                                          "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                          "unit": "short",
                                          "select":
                                                [{ "field": "kafka_AllTopicsMessagesInPerSec_OneMinuteRate", "alias": "1 Min", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "kafka_AllTopicsMessagesInPerSec_FiveMinuteRate", "alias": "5 Min", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "kafka_AllTopicsMessagesInPerSec_FifteenMinuteRate", "alias": "15 Min", "category": [{ "params": "","type":"max"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "AllTopics_Bytes_IN_PerSec": [{
                                           "measurement": "kafka.jolokia",
                                           "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                           "unit": "short",
                                           "select":
                                                [{ "field": "kafka_AllTopicsBytesInPerSec_OneMinuteRate", "alias": "1 Min", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "kafka_AllTopicsBytesInPerSec_FiveMinuteRate", "alias": "5 Min", "category": [{ "params": "","type":"max"}]},
                                                 { "field": "kafka_AllTopicsBytesInPerSec_FifteenMinuteRate", "alias": "15 Min", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }]
                                         }
                                      },

                                "Kafka Controller Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 401,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "ActiveController Count": [{
                                              "measurement": "kafka.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_ActiveControllerCount_Value", "alias": "ActiveController Count", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Offline Partition Count": [{
                                               "measurement": "kafka.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "kafka_OfflinePartitionsCount_Value", "alias": "Offline Partitions Count", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Controller Stats":
                                    {"datasource": "telegraf",
                                     "panelId": 451,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "LeaderElection RateAndTime Count": [{
                                              "measurement": "kafka.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                              "unit": "decbytes",
                                              "select":
                                                    [{ "field": "kafka_LeaderElectionRateAndTimeMs_Count", "alias": "Leader Election Rate", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "UncleanLeaderElectionsPerSec": [{
                                               "measurement": "kafka.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                               "unit": "decbytes",
                                               "select":
                                                    [{ "field": "kafka_UncleanLeaderElectionsPerSec_Count", "alias": "UncleanLeaderElectionsPerSec", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Request Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 501,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Produce TotalTime 99.9%": [{
                                              "measurement": "kafka.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_Produce-TotalTimeMs_999thPercentile", "alias": "produce", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Fetch Consumer TotalTime 99.9%": [{
                                               "measurement": "kafka.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "kafka_Fetch-Consumer-TotalTimeMs_999thPercentile", "alias": "fetch consumer", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Fetch Follower TotalTime 99.9%": [{
                                                "measurement": "kafka.jolokia",
                                                "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                                "unit": "decbytes",
                                                "select":
                                                    [{ "field": "kafka_Fetch-Follower-TotalTimeMs_999thPercentile", "alias": "fetch follower", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }]
                                             }
                                          },
                                "Replica Manager Metrics":
                                    {"datasource": "telegraf",
                                     "panelId": 551,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Under Replicated Partitions": [{
                                              "measurement": "kafka.jolokia",
                                              "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_UnderReplicatedPartitions_Value", "alias": "UnderReplicatedPartitions", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Partition Count": [{
                                               "measurement": "kafka.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "kafka_PartitionCount_Value", "alias": "Partition Count", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Leader Count": [{
                                               "measurement": "kafka.jolokia",
                                               "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                               "unit": "short",
                                               "select":
                                                    [{ "field": "kafka_LeaderCount_Value", "alias": "Leader Count", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                          }
                                },
                            "ISR Shrink/Expand":
                                 {"datasource": "telegraf",
                                  "panelId": 601,
                                  "span": 6,
                                  "alias": "$tag_host $col",
                                  "panelTitles" :
                                       { "Isr Expand": [{
                                           "measurement": "kafka.jolokia",
                                           "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                           "unit": "short",
                                           "select":
                                                 [{ "field": "kafka_IsrExpandsPerSec_Count", "alias": "ISR Expands", "category": [{ "params": "","type":"max"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                             }],
                                         "Isr Shrinks": [{
                                            "measurement": "kafka.jolokia",
                                            "extratag": [{ "key":"jolokia_agent_url", "operator": "=~", "value": "/kafka/" }],
                                            "unit": "short",
                                            "select":
                                                 [{ "field": "kafka_IsrShrinksPerSec_Count", "alias": "ISR Shrinks", "category": [{ "params": "","type":"max"}]}],
                                            "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                             }]
                                          }
                                       },
                            "Per Topic Stats 1":
                                    {"datasource": "telegraf",
                                     "panelId": 651,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "InternalMsg Bytes In Per Sec": [{
                                              "measurement": "kafka.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_internalMsg-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "kafka_internalMsg-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "path", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "ExternalMsg Bytes In Per Sec": [{
                                               "measurement": "kafka.jolokia",
                                               "unit": "short",
                                               "select":
                                                   [{ "field": "kafka_externalMsg-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                    { "field": "kafka_externalMsg-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Interaction Bytes In Per Sec": [{
                                                "measurement": "kafka.jolokia",
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "kafka_interaction-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "kafka_interaction-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                      [{ "params": "$interval", "type": "time" },
                                                       { "params": "host", "type": "tag" },
                                                       { "params": "null", "type": "fill" }]
                                                 }]
                                            }
                                          },
                            "Per Topic Stats 2":
                                    {"datasource": "telegraf",
                                     "panelId": 701,
                                     "span": 4,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "MaestroMsg Bytes In Per Sec": [{
                                              "measurement": "kafka.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_maestroMsg-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "kafka_maestroMsg-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "path", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Delivery Reciept Bytes In Per Sec": [{
                                               "measurement": "kafka.jolokia",
                                               "unit": "short",
                                               "select":
                                                   [{ "field": "kafka_deliveryReciept-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                    { "field": "kafka_deliveryReciept-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }],
                                            "Read Reciept Msg Bytes In Per Sec": [{
                                                "measurement": "kafka.jolokia",
                                                "unit": "short",
                                                "select":
                                                    [{ "field": "kafka_readReceiptMsg-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "kafka_readReceiptMsg-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                                "groupby":
                                                      [{ "params": "$interval", "type": "time" },
                                                       { "params": "host", "type": "tag" },
                                                       { "params": "null", "type": "fill" }]
                                                 }]
                                            }
                                          },
                            "Per Topic Stats 3":
                                    {"datasource": "telegraf",
                                     "panelId": 751,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "TriggerEvent Bytes In Per Sec": [{
                                              "measurement": "kafka.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_triggerEvent-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                     { "field": "kafka_triggerEvent-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "path", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "lastRead Bytes In Per Sec": [{
                                               "measurement": "kafka.jolokia",
                                               "unit": "short",
                                               "select":
                                                   [{ "field": "kafka_lastRead-BytesInPerSec_OneMinuteRate", "alias": "bytes inPerSec OneMin", "category": [{ "params": "","type":"max"}]},
                                                    { "field": "kafka_lastRead-MessagesInPerSec_OneMinuteRate", "alias": "messages inPerSec OneMin", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                            }
                                          },
                            "Misc":
                                    {"datasource": "telegraf",
                                     "panelId": 801,
                                     "span": 6,
                                     "alias": "$tag_host $col",
                                     "panelTitles" :
                                          { "Purgatory Size": [{
                                              "measurement": "kafka.jolokia",
                                              "unit": "short",
                                              "select":
                                                    [{ "field": "kafka_PurgatorySize_Value", "alias": "Purgatory Size", "category": [{ "params": "","type":"max"}]}],
                                              "groupby":
                                                    [{ "params": "$interval", "type": "time" },
                                                     { "params": "host", "type": "tag" },
                                                     { "params": "path", "type": "tag" },
                                                     { "params": "null", "type": "fill" }]
                                                }],
                                            "Broker State": [{
                                               "measurement": "kafka.jolokia",
                                               "unit": "short",
                                               "select":
                                                   [{ "field": "kafka_BrokerState_Value", "alias": "Broker State Value", "category": [{ "params": "","type":"max"}]}],
                                               "groupby":
                                                     [{ "params": "$interval", "type": "time" },
                                                      { "params": "host", "type": "tag" },
                                                      { "params": "null", "type": "fill" }]
                                                }]
                                            }
                                          },
                            "System Disk Metrics":
                                {"datasource": "telegraf",
                                 "panelId": 851,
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
                                     "panelId": 901,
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
                                     "panelId": 951,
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



