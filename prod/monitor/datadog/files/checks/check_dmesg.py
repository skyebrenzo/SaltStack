"""
    dmesg Check
    ported from pod_diagnostics for Sensu
"""
__version__ = "1.0.1"

from datadog_checks.base import AgentCheck
from datadog_checks.base.utils.subprocess_output import get_subprocess_output

class CheckDmesg(AgentCheck):

    def check(self, instance):
        instance_tags = instance.get('tags')
        try:
            out, err, retcode = get_subprocess_output(["dmesg", "-T"], self.log, raise_on_empty_output=False)
            error_logged = False
            for line in out.splitlines():
                if 'SLAB: Unable to allocate memory on' in line:
                    error_logged = True
                    message = 'SLAB ERROR: {}'.format(line)
                    break
                elif 'SLUB: Unable to allocate memory on' in line:
                    error_logged = True
                    message = 'SLUB ERROR: {}'.format(line)
                    break
                elif 'Out of memory' in line:
                    error_logged = True
                    message = 'OOM Killer: {}'.format(line)
                    break
                else:
                    pass
            if error_logged is True:
                self.log.warn(message)
                self.service_check('check_dmesg', AgentCheck.CRITICAL, message=message, tags=instance_tags)
            else:
                self.service_check('check_dmesg', AgentCheck.OK, message="No error detected in dmesg", tags=instance_tags)
        except Exception as e:
            self.log.error(e)
            self.service_check('check_dmesg', AgentCheck.CRITICAL, message=e, tags=instance_tags)
