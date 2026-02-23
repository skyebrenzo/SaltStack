#!/bin/bash
curl -XPUT 'http://localhost:9200/_watcher/watch/ce_check' -d '{
  "trigger" : {
    "schedule" : { "interval" : "1h" }
  },
  "input" : {
    "search" : {
      "request" : {
        "indices" : [ "tomcat" ],
        "types" : [ "tomcat" ],
        "body" : {
          "query": {
            "filtered": {
              "query": {
                "bool": {
                  "must": {
                    "match": {
                      "loglevel": "ERROR"
                    }
                  },
                  "should": [
                    {
                      "match": {
                        "class": "com.symphony.retention.RetentionService"
                      }
                    },
                    {
                      "match": {
                        "class": "com.gs.ti.wpt.lc.logging.service.AuditTrailLoggingServiceImpl"
                      }
                    },
                    {
                      "match": {
                        "class": "com.symphony.cecserviceweb.context.AppContext"
                      }
                    }
                  ],
                  "minimum_should_match": 1
                }
              },
              "filter": {
                "range": {
                  "@timestamp": {
                    "from": "now-1h",
                    "to": "now"
                  }
                }
              }
            }
          }
        }
      }
    }
  },
  "condition" : {
    "compare" : {
      "ctx.payload.hits.total" : {
        "gte" : 1
      }
    }
  },
  "actions" : {
    "send_email" : {
      "throttle_period": "10m",
      "email" : {
        "to" : "support_alert@symphony.com",
        "subject" : "Content Export Service Encountered errors for {{ctx.payload.hits.hits.0._source.host}}",
        "body" : "See attached json document for error information",
        "attach_data" : { "format" : "json"},
        "priority" : "high"
      }
    }
  }
}'
