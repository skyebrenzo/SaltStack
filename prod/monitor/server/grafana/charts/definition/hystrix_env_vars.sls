{#  -#}



{% set dashboard = { "type": "hystrix", "title": "- Hystrix Metrics", "id": "null", "version": "null", "description": "Hystrix Metrics",
                     "templating":
                          [{ "name": "client", "label": "Client", "query": "SHOW TAG VALUES WITH KEY = \\\"client\\\"", "sort": "1"},
                           { "name": "group", "label": "Group", "query": "SHOW TAG VALUES WITH KEY = \\\"group\\\" WHERE  client =~ /^$client$/", "sort": "1", "includeAll": "true"},
                           { "name": "env", "label": "Env", "query": "SHOW TAG VALUES WITH KEY = \\\"env\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/", "sort": "1", "includeAll": "true"},
                           { "name": "type", "label": "Type", "query": "SHOW TAG VALUES WITH KEY = \\\"type\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/", "sort": "1", "includeAll": "true"},
                           { "name": "logicalRegion", "label": "Region", "query": "SHOW TAG VALUES WITH KEY = \\\"logicalRegion\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/", "sort": "1", "includeAll": "true"},
                           { "name": "instance", "label": "Instance", "query": "SHOW TAG VALUES WITH KEY = \\\"instanceCount\\\" WHERE client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env =~ /^$env$/ and type =~ /^$type$/ and logicalRegion =~ /^$logicalRegion$/", "sort": "1", "includeAll": "true"},
                           { "name": "host_name", "label": "Host", "query": "SHOW TAG VALUES WITH KEY = \\\"host\\\" where client =~ /^$client$/ and \\\"group\\\" =~ /^$group$/ and env=~ /^$env$/ and type=~ /^$type$/ and logicalRegion=~ /^$logicalRegion$/ and instanceCount=~ /^$instance$/", "sort": "1", "includeAll": "true"}]
                       } -%}
{% set row = { "rowTitles" : [ "Message Bus Producer Metrics", "Message Bus Producer Status", "Search Social Message Metrics", "Search Social Message Status", "Directory Client User Metrics","Directory Client User Status"] } -%}
{% set panel = { "tag": [{"key": "client","operator": "=~","value":"/^$client$/"},
                         {"key": "group","operator": "=~", "value":"/^$group$/"},
                         {"key": "env","operator": "=~", "value":"/^$env$/"},
                         {"key": "instanceCount", "operator": "=~", "value": "/^$instance$/"},
                         {"key": "type", "operator": "=~", "value": "/^$type$/"},
                         {"key": "logicalRegion", "operator": "=~", "value": "/^$logicalRegion$/"},
                         {"key": "host", "operator": "=~", "value": "/^$host_name$/"}],
                "rowTitles": { "Message Bus Producer Metrics":
                                   {"datasource": "telegraf",
                                    "panelId": 301,
                                    "span": 4,
                                    "alias": "$tag_host $col",
                                    "panelTitles" :
                                          {"Thread Pool Metrics": [{
                                              "measurement": "jolokia.jolokia",
                                              "unit": "short",
                                              "select":
                                                 [{ "field": "hystrix_producer-pool_rollingMaxActiveThreads_Value", "alias": "Max # Active Threads", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_producer-pool_threadActiveCount_Value", "alias": "# Active Threads", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_producer-pool_queueSize_Value", "alias": "Queue Size", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_producer-pool_largestPoolSize_Value", "alias": "Largest # Simultaneous Threads", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_producer-pool_rollingCountThreadsExecuted_Value", "alias": "# Executed Threads", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_producer-pool_rollingCountCommandsRejected_Value", "alias": "# Commands Rejected", "category": [{ "params": "","type":"mean"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Circuit Breaker Metrics": [{
                                              "measurement": "jolokia.jolokia",
                                              "unit": "short",
                                              "select":
                                                 [{ "field": "hystrix_messagebus.producer_rollingCountSuccess_Value", "alias": "Rolling # Success", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_messagebus.producer_rollingCountShortCircuited_Value", "alias": "Rolling # Short Circuited", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_messagebus.producer_rollingCountFailure_Value", "alias": "Rolling # Failure", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_messagebus.producer_rollingCountTimeout_Value", "alias": "Rolling # Timeout", "category": [{ "params": "","type":"mean"}]},
                                                  { "field": "hystrix_messagebus.producer_rollingCountThreadPoolRejected_Value", "alias": "Rolling # Rejected", "category": [{ "params": "","type":"mean"}]}],
                                              "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                            "Latency": [{
                                               "measurement": "jolokia.jolokia",
                                               "unit": "short",
                                               "select":
                                                  [{ "field": "hystrix_messagebus.producer_latencyExecute_mean_Value", "alias": "mean", "category": [{ "params": "","type":"mean"}]},
                                                   { "field": "hystrix_messagebus.producer_latencyExecute_percentile_99_Value", "alias": "99 percentile", "category": [{ "params": "","type":"mean"}]},
                                                   { "field": "hystrix_datafeed.consumer_latencyExecute_percentile_25_Value", "alias": "25 percentile", "category": [{ "params": "","type":"mean"}]}],
                                               "groupby":
                                                  [{ "params": "$interval", "type": "time" },
                                                   { "params": "host", "type": "tag" },
                                                   { "params": "null", "type": "fill" }]
                                                   }]
                                             }
                                          },
                            "Message Bus Producer Status":
                                {"datasource": "telegraf",
                                 "panelId": 351,
                                 "span": 4,
                                 "alias": "$tag_host $col",
                                 "panelTitles" :
                                      { "Requests": [{
                                          "measurement": "jolokia.jolokia",
                                          "unit": "short",
                                          "select":
                                                [{ "field": "hystrix_messagebus.producer_countBadRequests_Value", "alias": "# Bad", "category": [{ "params": "","type":"mean"}]},
                                                 { "field": "hystrix_messagebus.producer_countSuccess_Value", "alias": "# Success", "category": [{ "params": "","type":"mean"}]}],
                                          "groupby":
                                                [{ "params": "$interval", "type": "time" },
                                                 { "params": "host", "type": "tag" },
                                                 { "params": "null", "type": "fill" }]
                                            }],
                                        "Error Percentage": [{
                                           "measurement": "jolokia.jolokia",
                                           "unit": "short",
                                           "type": "singlestat",
                                           "gauge": { "show": true, "minValue": 0, "maxValue": 100, "thresholdMarkers": true, "thresholdLabels": false },
                                           "select":
                                                [{ "field": "hystrix_messagebus.producer_errorPercentage_Value", "alias": "thread_count", "category": [{ "params": "","type":"mean"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }],
                                        "Circuit Breaker Status": [{
                                           "measurement": "jolokia.jolokia",
                                           "unit": "short",
                                           "select":
                                                [{ "field": "hystrix_messagebus.producer_isCircuitBreakerOpen_Value", "alias": "circuitOpen", "category": [{ "params": "","type":"distinct"}]}],
                                           "groupby":
                                                 [{ "params": "$interval", "type": "time" },
                                                  { "params": "host", "type": "tag" },
                                                  { "params": "null", "type": "fill" }]
                                            }]
                                         }
                                      },

                                              "Search Social Message Metrics":
                                                  {"datasource": "telegraf",
                                                                  "panelId": 901,
                                                                  "span": 6,
                                                                  "alias": "$tag_host $col",
                                                                  "panelTitles" :
                                                                        { "Circuit Breaker Metrics": [{
                                                                            "measurement": "jolokia.jolokia",
                                                                            "unit": "short",
                                                                            "select":
                                                                               [{ "field": "hystrix_search.socialmessage_rollingCountSuccess_Value", "alias": "Rolling # Success", "category": [{ "params": "","type":"mean"}]},
                                                                                { "field": "hystrix_search.socialmessage_rollingCountShortCircuited_Value", "alias": "Rolling # Short Circuited", "category": [{ "params": "","type":"mean"}]},
                                                                                { "field": "hystrix_search.socialmessage_rollingCountFailure_Value", "alias": "Rolling # Failure", "category": [{ "params": "","type":"mean"}]},
                                                                                { "field": "hystrix_search.socialmessage_rollingCountTimeout_Value", "alias": "Rolling # Timeout", "category": [{ "params": "","type":"mean"}]},
                                                                                { "field": "hystrix_search.socialmessage_rollingCountThreadPoolRejected_Value", "alias": "Rolling # Rejected", "category": [{ "params": "","type":"mean"}]}],
                                                                            "groupby":
                                                                               [{ "params": "$interval", "type": "time" },
                                                                                { "params": "host", "type": "tag" },
                                                                                { "params": "null", "type": "fill" }]
                                                                          }],
                                                                          "Latency": [{
                                                                             "measurement": "jolokia.jolokia",
                                                                             "unit": "short",
                                                                             "select":
                                                                                [{ "field": "hystrix_search.socialmessage_latencyExecute_mean_Value", "alias": "mean", "category": [{ "params": "","type":"mean"}]},
                                                                                 { "field": "hystrix_search.socialmessage_latencyExecute_percentile_99_Value", "alias": "99 percentile", "category": [{ "params": "","type":"mean"}]},
                                                                                 { "field": "hystrix_search.socialmessage_latencyExecute_percentile_25_Value", "alias": "25 percentile", "category": [{ "params": "","type":"mean"}]}],
                                                                             "groupby":
                                                                                [{ "params": "$interval", "type": "time" },
                                                                                 { "params": "host", "type": "tag" },
                                                                                 { "params": "null", "type": "fill" }]
                                                                                 }]
                                                                           }
                                                      },
                                                  "Search Social Message Status":
                                                      {"datasource": "telegraf",
                                                       "panelId": 951,
                                                       "span": 4,
                                                       "alias": "$tag_host $col",
                                                       "panelTitles" :
                                                            { "Requests": [{
                                                                "measurement": "jolokia.jolokia",
                                                                "unit": "short",
                                                                "select":
                                                                      [{ "field": "hystrix_search.socialmessage.socialmessage_countBadRequests_Value", "alias": "# Bad", "category": [{ "params": "","type":"mean"}]},
                                                                       { "field": "hystrix_search.socialmessage_countSuccess_Value", "alias": "# Success", "category": [{ "params": "","type":"mean"}]}],
                                                                "groupby":
                                                                      [{ "params": "$interval", "type": "time" },
                                                                       { "params": "host", "type": "tag" },
                                                                       { "params": "null", "type": "fill" }]
                                                                  }],
                                                              "Error Percentage": [{
                                                                 "measurement": "jolokia.jolokia",
                                                                 "type": "singlestat",
                                                                 "unit": "short",
                                                                 "gauge": { "show": true, "minValue": 0, "maxValue": 100, "thresholdMarkers": true, "thresholdLabels": false },
                                                                 "select":
                                                                      [{ "field": "hystrix_search.socialmessage_errorPercentage_Value", "alias": "thread_count", "category": [{ "params": "","type":"mean"}]}],
                                                                 "groupby":
                                                                       [{ "params": "$interval", "type": "time" },
                                                                        { "params": "host", "type": "tag" },
                                                                        { "params": "null", "type": "fill" }]
                                                                  }],
                                                              "Circuit Breaker Status": [{
                                                                 "measurement": "jolokia.jolokia",
                                                                 "unit": "short",
                                                                 "select":
                                                                      [{ "field": "hystrix_search.socialmessage_isCircuitBreakerOpen_Value", "alias": "circuitOpen", "category": [{ "params": "","type":"distinct"}]}],
                                                                 "groupby":
                                                                       [{ "params": "$interval", "type": "time" },
                                                                        { "params": "host", "type": "tag" },
                                                                        { "params": "null", "type": "fill" }]
                                                              }]
                                                           }
                                                      },



                                                  "Directory Client User Metrics":
                                                      {"datasource": "telegraf",
                                                                      "panelId": 1201,
                                                                      "span": 6,
                                                                      "alias": "$tag_host $col",
                                                                      "panelTitles" :
                                                                            { "Circuit Breaker Metrics": [{
                                                                                "measurement": "jolokia.jolokia",
                                                                                "unit": "short",
                                                                                "select":
                                                                                   [{ "field": "hystrix_directoryClient.userConnectionGetMultiple_rollingCountSuccess_Value", "alias": "Rolling # Success", "category": [{ "params": "","type":"mean"}]},
                                                                                    { "field": "hystrix_directoryClient.userConnectionGetMultiple_rollingCountShortCircuited_Value", "alias": "Rolling # Short Circuited", "category": [{ "params": "","type":"mean"}]},
                                                                                    { "field": "hystrix_directoryClient.userConnectionGetMultiple_rollingCountFailure_Value", "alias": "Rolling # Failure", "category": [{ "params": "","type":"mean"}]},
                                                                                    { "field": "hystrix_directoryClient.userConnectionGetMultiple_rollingCountTimeout_Value", "alias": "Rolling # Timeout", "category": [{ "params": "","type":"mean"}]},
                                                                                    { "field": "hystrix_directoryClient.userConnectionGetMultiple_rollingCountThreadPoolRejected_Value", "alias": "Rolling # Rejected", "category": [{ "params": "","type":"mean"}]}],
                                                                                "groupby":
                                                                                   [{ "params": "$interval", "type": "time" },
                                                                                    { "params": "host", "type": "tag" },
                                                                                    { "params": "null", "type": "fill" }]
                                                                              }],
                                                                              "Latency": [{
                                                                                 "measurement": "jolokia.jolokia",
                                                                                 "unit": "short",
                                                                                 "select":
                                                                                    [{ "field": "hystrix_directoryClient.userConnectionGetMultiple_latencyExecute_mean_Value", "alias": "mean", "category": [{ "params": "","type":"mean"}]},
                                                                                     { "field": "hystrix_directoryClient.userConnectionGetMultiple_latencyExecute_percentile_99_Value", "alias": "99 percentile", "category": [{ "params": "","type":"mean"}]},
                                                                                     { "field": "hystrix_directoryClient.userConnectionGetMultiple_latencyExecute_percentile_25_Value", "alias": "25 percentile", "category": [{ "params": "","type":"mean"}]}],
                                                                                 "groupby":
                                                                                    [{ "params": "$interval", "type": "time" },
                                                                                     { "params": "host", "type": "tag" },
                                                                                     { "params": "null", "type": "fill" }]
                                                                                     }]
                                                                               }
                                                          },
                                              "Directory Client User Status":
                                                  {"datasource": "telegraf",
                                                   "panelId": 1251,
                                                   "span": 4,
                                                   "alias": "$tag_host $col",
                                                   "panelTitles" :
                                                        { "Requests": [{
                                                            "measurement": "jolokia.jolokia",
                                                            "unit": "short",
                                                            "select":
                                                                  [{ "field": "hystrix_directoryClient.userConnectionGetMultiple_countBadRequests_Value", "alias": "# Bad", "category": [{ "params": "","type":"mean"}]},
                                                                   { "field": "hystrix_directoryClient.userConnectionGetMultiple_countSuccess_Value", "alias": "# Success", "category": [{ "params": "","type":"mean"}]}],
                                                            "groupby":
                                                                  [{ "params": "$interval", "type": "time" },
                                                                   { "params": "host", "type": "tag" },
                                                                   { "params": "null", "type": "fill" }]
                                                              }],
                                                          "Error Percentage": [{
                                                             "measurement": "jolokia.jolokia",
                                                             "type": "singlestat",
                                                             "unit": "short",
                                                             "gauge": { "show": true, "minValue": 0, "maxValue": 100, "thresholdMarkers": true, "thresholdLabels": false },
                                                             "select":
                                                                  [{ "field": "hystrix_directoryClient.userConnectionGetMultiple_errorPercentage_Value", "alias": "thread_count", "category": [{ "params": "","type":"mean"}]}],
                                                             "groupby":
                                                                   [{ "params": "$interval", "type": "time" },
                                                                    { "params": "host", "type": "tag" },
                                                                    { "params": "null", "type": "fill" }]
                                                              }],
                                                          "Circuit Breaker Status": [{
                                                             "measurement": "jolokia.jolokia",
                                                             "unit": "short",
                                                             "select":
                                                                  [{ "field": "hystrix_directoryClient.userConnectionGetMultiple_isCircuitBreakerOpen_Value", "alias": "circuitOpen", "category": [{ "params": "","type":"distinct"}]}],
                                                             "groupby":
                                                                   [{ "params": "$interval", "type": "time" },
                                                                    { "params": "host", "type": "tag" },
                                                                    { "params": "null", "type": "fill" }]
                                                          }]
                                                       }
                                         },



                                       }
                                    }
                                  -%}
