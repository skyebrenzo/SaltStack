from datadog_checks.base import AgentCheck

import requests
import json

__version__ = "1.0.0"


class DeadLockCheck(AgentCheck):

    check_name = "check_deadlock"
    
    def check(self,instance):
         url = instance.get('url')
         name = instance.get('name')
         instance_tags = instance.get('tags')
         try:
            req_resp = requests.get(url=url, verify=False)
            deadLockThreads = req_resp.json()['value']
            if deadLockThreads is None:
                message = "No deadlock detected"
                self.service_check(self.check_name, AgentCheck.OK, message=message,tags = instance_tags)
            else:
                message = "deadlock detected"
                self.service_check(self.check_name, AgentCheck.CRITICAL, message=message,tags = instance_tags)
         except Exception as e:
              message = "Error connecting to the service/url {} {}".format(name,e)
              self.log.error(message)
              self.service_check(self.check_name, AgentCheck.CRITICAL, message=message,tags = instance_tags)

