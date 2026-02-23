# Copyright (c) 2015 Symphony, Inc. or its affiliates.
# All Rights Reserved
#
# Author: jerome
#

import boto.ec2
import re
import pprint

class AwsEC2Data():
    debug = False
    cred_profile = None
    regions = []
    connections = {}
    private_hosts_map = {}
    public_hosts_map = {}
    default_hostname = 'noname'
    default_hostdomain = 'symphony.com'
    unknown_domain = 'unknown.vpc.domain'

    vpc_domain_map = {'vpc-XXXXXXXX': 'symphony.com',        # prod-east
                      'vpc-YYYYYYYY': 'symphony.com',        # prod-west
                      'vpc-AAAAAAAA': 'symphony.com',        # dev-east
                      'vpc-BBBBBBBB': 'symphony.com',        # dev-west
                      }

    def __init__(self, regions=None, cred_profile=None):
        self.log("AwsEC2Data: constructor")
        if regions is None:
            self.regions = ['us-east-1']
        else:
            self.regions = regions
        if cred_profile is not None:
            self.cred_profile = cred_profile

    def set_regions(self, regions=None):
        self.regions = regions

    def set_cred_profile(self, cred_profile=None):
        self.cred_profile = cred_profile

    def connect(self):
        self.log("AwsEC2Data: connect")
        for reg in self.regions:
            self.log("reg is: " + reg)
            conn = boto.ec2.connect_to_region(reg, profile_name=self.cred_profile)
            self.connections[reg] = conn

    def get_hosts_both_ips(self):
        private_hosts = self.get_hosts_ips('private', 'i-');
        public_hosts = self.get_hosts_ips('public', 'e-');
        public_hosts_no_prefix = self.get_hosts_ips('public');
        both_hosts = dict(private_hosts.items() + public_hosts.items() + public_hosts_no_prefix.items())
        return both_hosts

    def get_hosts_private_ips(self):
        if not self.private_hosts_map:
            self.private_hosts_map = self.get_hosts_ips("private")
            return self.private_hosts_map
        else:
            return self.private_hosts_map

    def get_hosts_public_ips(self):
        if not self.public_hosts_map:
            self.public_hosts_map = self.get_hosts_ips("public")
            return self.public_hosts_map
        else:
            return self.public_hosts_map

    def get_hosts_ips(self, ips_type="private", hostname_prefix=None):
        self.log("AwsEC2Data: get_hosts_ips")
        hosts_map = {}

        for reg in self.regions:
            if not self.connections[reg]:
                self.log("no connections for region: " + reg, "warn")
                continue

            reservations = self.connections[reg].get_all_reservations()
            if not reservations:
                self.log("no instances for region: " + reg, "warn")
                continue

            instances = [i for r in reservations for i in r.instances]
            for inst in instances:
                #pprint.pprint(vars(inst))
                self.log("---")
                self.log("id: " + inst.id)

                if inst.state == 'running':
                    # handle the hostname
                    hostname = self.default_hostname
                    hostdomain = self.unknown_domain
                    if 'Name' in inst.tags:
                        #print "%s (%s) [%s]" % (inst.tags['Name'], inst.id, inst.state)
                        self.log(inst.tags['Name'] + " (" + inst.id + ")" + " [" + inst.state + "]")
                        hostname = inst.tags['Name']
                        hostname = hostname.encode('utf-8')
                        hostname = re.sub('\s+', '_', hostname)
                        hostname = hostname.lower()
                        if hostname_prefix:
                            hostname = hostname_prefix + hostname
                    else:
                        # server without name: unable to make a hostname entry
                        self.log("inst.id [inst.state]")
                        continue

                    # ignore TERM'ed instances
                    if hostname.startswith('term'):
                        continue

                    # handle the host ip
                    hostip = inst.private_ip_address
                    if ips_type == "public":
                        hostip = inst.ip_address

                    # use to map VPC to different domains
                    # for now, just map everything to symphony.com
                    #if inst.vpc_id and inst.vpc_id in self.vpc_domain_map:
                    #    self.log("vpc_id: " + inst.vpc_id)
                    #    hostdomain = self.vpc_domain_map[inst.vpc_id]
                    hostdomain = self.default_hostdomain

                    # debug stuff
                    #print "%s\t%s.%s %s" % (inst.private_ip_address, hostname, self.domain, hostname)
                    self.log("hostname: " + hostname)
                    self.log("hostdomain: " + hostdomain)
                    self.log("private dns name: " + inst.private_dns_name)
                    self.log("private ip: " + inst.private_ip_address)
                    if not inst.public_dns_name:
                        self.log("public dns name: N/A")
                    else:
                        self.log("public dns name: " + inst.public_dns_name)
                    if not inst.ip_address:
                        self.log("public ip: N/A")
                    else:
                        self.log("public ip: " + inst.ip_address)

                    hosts_map[hostname] = \
                    {'hostname': hostname, 'hostip': hostip,
                     'private_ip': inst.private_ip_address, 'public_ip': inst.ip_address,
                     'vpc_id': inst.vpc_id, 'hostdomain': hostdomain,
                    }
        return hosts_map

    def log(self, out, level="debug"):
        if self.debug and level.lower() == "debug":
            print "debug: " + out
        elif level.lower() == "error":
            print "error: " + out
        elif level.lower() == "warn":
            print "warn: " + out
        elif level.lower() == "info":
            print "info: " + out
