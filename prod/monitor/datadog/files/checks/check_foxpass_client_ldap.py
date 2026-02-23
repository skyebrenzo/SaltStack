"""
    Foxpass Client Check LDAP
    Checks to see if host can reach Foxpass LDAP server
"""
__version__ = "1.0.0"

from datadog_checks.base import AgentCheck
from datadog_checks.base.utils.subprocess_output import get_subprocess_output

class CheckFoxpassClient(AgentCheck):

    def check(self, instance):
        instance_tags = instance.get('tags')

        # Check LDAP entry
        service = "check_foxpass_client_ldap"
        try:
            out, err, retcode = get_subprocess_output(["getent", "passwd", "foxpass.monitoring"], self.log, raise_on_empty_output=False)
            if retcode == 0:
                m = "found foxpass.monitoring account in ldap"
                self.service_check(service, AgentCheck.OK, message=m, tags=instance_tags)
            else:
                m = "couldn't find foxpass.monitoring account in ldap, host may have connection problems to foxpass ldap"
                self.log.warn(m)
                self.service_check(service, AgentCheck.CRITICAL, message=m, tags=instance_tags)
        except Exception as e:
            self.log.error(e)
            self.service_check(service, AgentCheck.CRITICAL, message=e, tags=instance_tags)
