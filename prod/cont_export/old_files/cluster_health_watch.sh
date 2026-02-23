#!/bin/bash

curl -XPUT 'http://localhost:9200/_watcher/watch/cluster_health_watch' -d '{
  "trigger" : {
    "schedule" : { "interval" : "1h" }
  },
  "input" : {
    "http" : {
      "request" : {
       "host" : "localhost",
       "port" : 9200,
       "path" : "/_cluster/health"
      }
    }
  },
  "condition" : {
    "compare" : {
      "ctx.payload.status" : { "eq" : "red" }
    }
  },
  "actions" : {
    "send_email" : {
      "email" : {
        "to" : "symphony-engservices@symphony.com",
        "subject" : "ElasticSearch cluster \"{{ctx.payload.cluster_name}}\" health status: Red",
        "body" : "Info:\n{{ctx.payload}}"
      }
    }
  }
}'


# testing pr
