# Copyright (c) 2015 Symphony, Inc. or its affiliates.
# All Rights Reserved
#
# Author: jerome
#

#import os.path
#import os.getpid
import os
from aws_ec2_data import AwsEC2Data
import tempfile
import shutil
import pprint

class SyncNameServer():
    """
    Class to review all running AWS EC2 Instances and make sure they have correct DNS entries in NameServer
    """
    debug = False
    hosts_map = {}
    output_file_path = ""
    header_file_path = "/etc/hosts.header"
    footer_file_path = "/etc/hosts.footer"
    region = 'us-east-1'
    #cred_profile_prefix = 'symphony-aws-'
    cred_profile_prefix = 'infra-tools-'
    print_output = False
    write_output = True

    pods = []
    all_pods = [
        ['us-east-1', 'prod'],
        ['us-east-1', 'baml'],
        ['us-east-1', 'blackrock'],
        ['us-east-1', 'bnymellon'],
        ['us-east-1', 'citadel'],
        ['us-east-1', 'citi'],
        ['us-east-1', 'creditsuisse'],
        ['us-east-1', 'db'],
        ['us-east-1', 'gs'],
        ['us-east-1', 'hsbc'],
        ['us-east-1', 'jefferies'],
        ['us-east-1', 'jpm'],
        ['us-east-1', 'maverickcap'],
        ['us-east-1', 'morganstanley'],
        ['us-east-1', 'nomura'],
        ['us-east-1', 'wellsfargo'],
    ]
    dev_pods = [
        ['us-west-2', 'dev'],    # includes dev6 and dev7
        ['us-west-2', 'dev4'],
        ['us-west-2', 'dev5'],
        ['us-west-2', 'qa'],
    ]

    def __init__(self):
        self.log("SyncNameServer: constructor")

    def main(self):
        self.log("SyncNameServer: main")

    def do_process_ips_xxx(self, ips_type="private"):
        self.log("inside do_process_ips")

    def do_process_ips(self, ips_type=['private']):
        self.log("SyncNameServer: do_process_ips: pod:")

        tmp_output_file = open('/tmp/sync_nameserver_' + str(os.getpid()), 'w')

        # add header to target
        self.do_write_output_snippet(self.header_file_path, tmp_output_file)

        # generate content into target
        for pod in self.pods:
            pod_region = pod[0]
            pod_name = pod[1]
            self.do_process_ips_per_pod(ips_type, pod_region, pod_name, tmp_output_file)

        # add footer to target
        self.do_write_output_snippet(self.footer_file_path, tmp_output_file)
        tmp_output_file.close()

        # move old file over to keep file handle open for dnsmasq
        if os.path.isfile(self.output_file_path):
            os.rename(self.output_file_path, self.output_file_path + '.last')

        # copy over generated file to target file
        shutil.copyfile(tmp_output_file.name, self.output_file_path)

        # cleanup
        os.remove(tmp_output_file.name)

    def do_process_ips_per_pod(self, ips_type=['private'], region=None, pod_name=None, output_file=None):
        self.log("SyncNameServer: do_process_ips_per_pod: %s" % pod_name)

        # connect to AWS
        aws_data = AwsEC2Data([region])
        aws_data.debug = self.debug
        aws_data.set_cred_profile(self.cred_profile_prefix + pod_name)
        aws_data.connect()

        # get hosts data
        if 'both' in ips_type:
            self.hosts_ips_map = aws_data.get_hosts_both_ips()
        elif 'public' in ips_type:
            self.hosts_ips_map = aws_data.get_hosts_public_ips()
        elif 'private' in ips_type:
            self.hosts_ips_map = aws_data.get_hosts_private_ips()
        else:
            self.hosts_ips_map = aws_data.get_hosts_private_ips()

        # output hosts data
        self.do_print_output(self.hosts_ips_map)
        self.do_write_output(self.hosts_ips_map, output_file)

    def set_region(self, region):
        self.region = region

    def set_pod(self, pod):
        pod = pod.strip(',.').lower()
        if pod == 'all':
            self.set_all_pods()
        elif pod == 'dev':
            self.set_dev_pods()
        elif pod == 'all+':
            self.pods = []
            self.pods.extend(self.all_pods)
            self.pods.extend(self.dev_pods)
        else:
            self.pods.append([self.region, pod])

    def set_all_pods(self):
        self.pods = self.all_pods

    def set_dev_pods(self):
        self.pods = self.dev_pods

    def set_cred_profile_prefix(self, prefix):
        self.cred_profile_prefix = prefix

    def set_output_file(self, output_file):
        self.output_file_path = output_file

    def do_write_output(self, hosts_map, output_file):
        self.log("inside do_write_output")
        if not self.output_file_path:
            self.log("empty output_file_path")
            return
        else:
            sorted(hosts_map, key=hosts_map.get)
            for key in sorted(hosts_map.keys()):
                host_values = hosts_map[key]
                host_ip = host_values['hostip']
                host_name = host_values['hostname']
                host_domain = host_values['hostdomain']
                if host_ip and host_name and host_domain:
                    line = "%s \t%s.%s %s\n" % (host_ip, host_name, host_domain, host_name)
                    output_file.write(line)

    def do_write_output_snippet(self, snippet_file_path, target_file):
        if os.path.isfile(snippet_file_path):
            with open(snippet_file_path, "r") as snippet_file:
                data = snippet_file.read()
                target_file.write(data)

    def do_print_output(self, hosts_map):
        self.log("inside do_print_output")
        if self.print_output or not self.output_file_path or self.debug:
            self.do_print_output_snippet(self.header_file_path)

            sorted(hosts_map, key=hosts_map.get)
            for key in sorted(hosts_map.keys()):
                host_values = hosts_map[key]
                print "%s\t%s.%s %s" % (host_values['hostip'],
                                     host_values['hostname'],
                                     host_values['hostdomain'],
                                     host_values['hostname'])

            self.do_print_output_snippet(self.footer_file_path)

    def do_print_output_snippet(self, snippet_file_path):
        if os.path.isfile(snippet_file_path):
            with open(snippet_file_path, "r") as snippet_file:
                data = snippet_file.read()
                print data

    def log(self, out, level="debug"):
        if self.debug and level.lower() == "debug":
            print "debug: " + out
        elif level.lower() == "error":
            print "error: " + out
        elif level.lower() == "warn":
            print "warn: " + out
        elif level.lower() == "info":
            print "info: " + out
