from datadog_checks.base import AgentCheck
from datadog_checks.base.utils.subprocess_output import get_subprocess_output
import re

"""
Check to find the failing components in the SBE aggregated Check
Supports both inclusion and exlusion list.
"""

class CheckMtu(AgentCheck):

    def get_mtu(self):
        routeinfo, err, retcode = get_subprocess_output(["ip","route"], self.log, raise_on_empty_output=True)
        interface = re.search('.*dev (\w+) .*', routeinfo).groups()[0]
        path = "/sys/class/net/{}/mtu".format(interface)
        mtuinfo, err, retcode  = get_subprocess_output(['cat', path],self.log, raise_on_empty_output=True)
        return int(mtuinfo)

    def check(self, instance):
        instance_tags = instance.get('tags')
        instance_mtu = instance.get('mtu')
        try:
            mtu = self.get_mtu()
            if mtu == int(instance_mtu):
                self.service_check('check_mtu', AgentCheck.OK, message="MTU matches",tags = instance_tags)
            else:
                message = "MTU is {}".format(mtu)
                self.service_check('check_mtu', AgentCheck.CRITICAL, message=message,tags = instance_tags)
        except Exception as e:
            self.service_check('check_mtu', AgentCheck.CRITICAL, message=e,tags = instance_tags)