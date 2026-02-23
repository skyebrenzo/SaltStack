from datadog_checks.base import AgentCheck

import requests
import json

__version__ = "1.0.1"

"""
Check to find the failing components in the SBE aggregated Check
Supports both inclusion and exlusion list.
"""


class AggregatedCheck(AgentCheck):

    def check(self, instance):
        url = instance.get('url')
        includes = instance.get('includes')
        excludes = instance.get('excludes')
        instance_tags = instance.get('tags')
        try:
            self.req_resp = requests.get(url, verify=False)
            status_dict = json.loads(self.req_resp.text)
            passed = []
            failed = []
            for key, value in status_dict.items():
                if (key in includes) or (len(includes) == 0):
                    if key not in excludes:
                        if value is False:
                            failed.append(key)
                        else:
                            passed.append(key)

            if len(failed) > 0 :
               self.service_check('sbe_aggregated_check', AgentCheck.CRITICAL, message='Failed:{}'.format(','.join(failed))+'.Passed:{}'.format(','.join(passed)),tags = instance_tags)
            else:
                self.service_check('sbe_aggregated_check', AgentCheck.OK, message='Passed:{}'.format(','.join(passed)),tags = instance_tags)

        except Exception as e:
            self.service_check('sbe_aggregated_check', AgentCheck.CRITICAL, message=e,tags = instance_tags)
        
    
