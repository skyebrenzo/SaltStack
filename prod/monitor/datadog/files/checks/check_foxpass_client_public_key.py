"""
    Foxpass Client Check Public Key
    Tests if host can obtain Foxpass client public key
"""
__version__ = "1.0.0"

import socket
import requests
from datadog_checks.base import AgentCheck

class CheckFoxpassClient(AgentCheck):

    def check(self, instance):
        instance_tags = instance.get('tags')
        cloud_provider = instance.get('cloud_provider')
        foxpass_api_key = instance.get('foxpass_api_key')
        foxpass_api_url = instance.get('foxpass_api_url')
        foxpass_user = instance.get('foxpass_user')

        # Check public key retrieval 
        #### need to update it to handle both GCE and AWS...
        service = "check_foxpass_client_public_key"
        try:
            hostname = socket.gethostname()
            auth_header = {'Authorization': 'Token ' + foxpass_api_key}

            # API request body contains different payload depending on cloud provider
            if cloud_provider == 'aws':
                r = requests.get("http://169.254.169.254/latest/meta-data/instance-id")
                aws_instance_id = r.text
                r = requests.get("http://169.254.169.254/latest/meta-data/placement/availability-zone")
                aws_region_id = r.text[:-1]
                payload = {'user': foxpass_user, 'hostname': hostname, 'aws_instance_id': aws_instance_id, 'aws_region_id': aws_region_id}
            elif cloud_provider == 'gce':
                payload = {'user': foxpass_user, 'hostname': hostname}
            else:
                raise Exception("Unknown cloud provider")

            # Make request to obtain public key
            r = requests.get("https://foxpass.symphony.com/api/sshkeys", headers=auth_header, params=payload)

            if len(r.text) > 0:
                self.service_check(service, AgentCheck.OK, message="foxpass public key for foxpass.monitoring retrieved successfully", tags=instance_tags)
            else:
                m = 'foxpass public key for foxpass.monitoring not retrieved successfully'
                self.log.warn(m)
                self.service_check(service, AgentCheck.CRITICAL, message=m, tags=instance_tags)
        except Exception as e:
            self.log.error(e)
            self.service_check(service, AgentCheck.CRITICAL, message=e, tags=instance_tags)
