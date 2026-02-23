from datadog_checks.base import AgentCheck

import requests
import json

__version__ = "1.0.0"


class LogstashPipelineHealth(AgentCheck):

    check_name = "check_logstash_pipeline"
    
    def check(self,instance):
         url = instance.get('url')
         instance_tags = instance.get('tags')
         pipeline_name = instance.get('pipeline')
         try:
            update_url = "{}{}".format(url,pipeline_name)
            req_resp = requests.get(url=update_url, verify=False)
            error_stamp = req_resp.json()['pipelines'][pipeline_name]['reloads']['last_error']
            if error_stamp is None:
                message = "No errors detected"
                self.service_check(self.check_name, AgentCheck.OK, message=error_stamp,tags = instance_tags)
            else:
                message = "Error in pipeline"
                self.service_check(self.check_name, AgentCheck.CRITICAL, message=error_stamp,tags = instance_tags)
         except Exception as e:
              message = "Error connecting to the service/url {} {}".format(pipeline_name,e)
              self.log.error(message)
              self.service_check(self.check_name, AgentCheck.CRITICAL, message=message,tags = instance_tags)
