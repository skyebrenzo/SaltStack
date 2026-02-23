from datadog_checks.base import AgentCheck

import requests
import re
import json
import yaml

__version__ = "1.0.1"

"""
Script for scrapping metris those were exposed via jolokia endpoint.

Example config


instances:

  - url: http://localhost:11503/xpod-server/read/
    name: xpod_server
    metrics:
        - name: threadcount
          mbean: java.lang:type=Threading
          attribute: ThreadCount
          type: counter
    tags:
        - service:xpod-server

"""

class JolokiaCheck(AgentCheck):


    def check(self,instance):
         url = instance.get('url')
         name = instance.get('name')
         metrics = instance.get('metrics')
         tags = instance.get('tags')
         try:
             for metric in metrics:
                # Reading the response from the URL
                req_resp = requests.get(url="{}{}".format(url,metric['mbean']), verify=False)
                value = 0
                # Parsing the response based on the configs in the metric conf.d/xpod_server.d/metrics.yaml
                try:
                    value = req_resp.json()['value'][metric['attribute']][metric['path']] if 'path' in metric.keys() \
                        else req_resp.json()['value'][metric['attribute']]
                except Exception as parseerror:
                    self.log.error("Failed to parse metric {} with error {}".format(metric['name'],parseerror))
                    value = 0
                # Submitting the value as a guage
                # TODO: Support more metrics type like counter, historgram, rate.
                self.gauge(
                    "{}_{}_{}".format(name,metric['name'],metric['path']) if 'path' in metric.keys() \
                         else "{}_{}".format(name,metric['name']  ),
                    value,
                    tags=tags,
                )
                self.log.info("metric {} value: {}".format(metric['name'],value)) 
         except Exception as e:
             # Handle exception
             self.log.error("Unable to submit following metric {} with error {}".format(name,e))
    
