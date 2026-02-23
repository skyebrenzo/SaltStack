from datadog_checks.base import AgentCheck
import psutil

"""
Check to find the total threads running in a pod at a give time.
"""


class ThreadCount(AgentCheck):

    def find_total_threads(self,**kwargs):
        count = 0
        for proc in psutil.process_iter():
            count +=  len(proc.threads()) # get the threads used by the process
        return count

    def check(self, instance):
        thread_critical_count = instance.get('thread_count_critical')
        thread_warning_count = instance.get('thread_count_warning')
        instance_tags = instance.get('tags')
        check_name = "check_thread_count"
        thread_count = self.find_total_threads()

        if thread_count > thread_critical_count:
            message  = "Thread count {} exceeded the critical limit {}".format(thread_count,thread_critical_count)
            self.service_check(check_name, AgentCheck.CRITICAL, message=message,tags = instance_tags)
        elif thread_count > thread_warning_count:
            message  = "Thread count {} exceeded the warning limit {}".format(thread_count,thread_warning_count)
            self.service_check(check_name, AgentCheck.WARNING, message=message,tags = instance_tags)
        else:
            message  = "Thread count {} is in the limit".format(thread_count)
            self.service_check(check_name, AgentCheck.OK, message=message,tags = instance_tags)