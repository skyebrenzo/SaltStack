import requests
import urllib.error
import sys

"""
    ported from pod_diagnostics for Sensu
"""
__version__ = "1.0.0"

from urllib.request import urlopen
from urllib.request import HTTPError
from urllib.request import URLError
from datadog_checks.base import AgentCheck

GCE_STATUS_ENDPOINT = 'https://status.cloud.google.com/incidents.json'

class CheckGceStatus(AgentCheck):

  def check(self, instance):
    instance_tags = instance.get('tags')
    try:
        gce_response = requests.request('GET', GCE_STATUS_ENDPOINT, timeout=15)
        failed = []
        for i in gce_response.json():
            if not i['end']:
                failed.append(i['external_desc'])
    except urllib.error.HTTPError as error:
        failed.append(error)
    except URLError as error:
        failed.append(error)
    if len(failed) > 0 :
        self.service_check('cloud_provider_check', AgentCheck.CRITICAL, message='Failed:{}'.format(','.join(failed)),tags = instance_tags)
    else:
        self.service_check('cloud_provider_check', AgentCheck.OK, message='No incidents detected at the moment', tags = instance_tags)
