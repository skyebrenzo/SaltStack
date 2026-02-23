#!/usr/bin/env python
'''
Gather Host details and parse host which are configurable
for Enhanced Networking
'''

import argparse
import ConfigParser
import json
import salt.client
import boto3
import pprint
import sys
import os



#----------------------------------------------
# TO DO: collect safeguards and verify outputs
# ----------------------------------------------


class awsConfig(dict):
    def __init__(self):
        self.aws_profile_config()
        self.cli_args()

    def has_config(self, name):
        if hasattr(self, name):
            return getattr(self, name)
        else:
            return False

    def to_safe(self, word):
    #Converts '-' characters in a string to underscores so they can be
    #properly used here
        return word.replace('-', '_')

    def aws_profile_config(self):
    #read saltmaster aws profiles
        config = ConfigParser.ConfigParser()
        config_file = "/root/.aws/credentials"
        if not os.path.isfile(config_file):
            print "No config file found!!"
            return
        config.read(config_file)
        self.profiles = config.sections()
        print "AWS Profiles on current host:"
        for profile in self.profiles:
            print "%40s" %(profile)
            if config.has_option(profile, 'region'):
                value = config.get(profile, 'region')
                profile = self.to_safe(profile)
                setattr(self, profile, value)

    def cli_args(self):
        """Host Argument Parser"""
        parse = argparse.ArgumentParser(
            usage= '%(prog)s',
                    description= 'Salt Client ENC Tool'
            )
        parse.add_argument(
           '-n',
           '--hosts',
           help='Review hosts',
           action='store',
           required=True
        )
        parse.add_argument(
           '-k',
           '--kernel-type',
           help='Modify only specific kernel',
           action='store',
           required=False
        )
        parse.add_argument(
           '-p',
           '--host-profile',
           help='Specify AWS environ',
           action='store',
           required=False
        )
        #return vars(parse.parse_args())
        args = parse.parse_args()
        prof_options = [
                    'kernel_type',
                    'host_profile',
                    'hosts']
        for arg in prof_options:
            if getattr(args, arg):
                print "args.%s = %s" % (arg, getattr(args, arg))
                setattr(self, arg, getattr(args, arg))


    def get_userdefined_host_profile(self, default):
        if self.has_config('host_profile'):
            return self.has_config('host_profile')
        return default


class aws_operations():

    def __init__(self, minions, client):

        self.client = client
        self.succ_int = {}
        self.failed_int = {}
        for instance, int_id in minions.items():
            print"----------------------------------------------------"
            print("running attribute modifications:\n")
            print "\t",{instance:int_id}
            print "\n"
            self.instance_name = instance
            self.stop_inst(int_id)
            try:
                self.mod_inst(int_id)
            except:
                print "modifications failed, Restart instance and re-run script for host: ", self.instance_name
                self.failed_int.update({self.instance_name:int_id})
            self.verify_inst(int_id)


    def verify_inst(self, int_id):
        client = self.client
        response = client.describe_instance_attribute(
              InstanceId=int_id,
              Attribute='sriovNetSupport')
        status = client.describe_instance_status(
                InstanceIds=[int_id],
                IncludeAllInstances=True
            )
        print '\n%55s\n'% (self.instance_name)
        print json.dumps(response, indent=2, sort_keys=True)
        print "\n Instance Status \n"
        print json.dumps(status, indent=4, sort_keys=True)
        return verify_inst(self.succ_int, self.failed_int)

    def check(self, int_id):
        client = self.client
        response = client.describe_instance_attribute(
              InstanceId=int_id,
              Attribute='sriovNetSupport')
        print '%75s'% (self.instance_name)
        print(response)
        if (bool(response['SriovNetSupport'])):
            print (response['SriovNetSupport'])
            print"Instance updated, verify value SIMPLE is expected"
        else:
            print "Instance needs to be updated..running..."
        return bool(response['SriovNetSupport'])

    def stop_inst(self, int_id):
        client = self.client
        if not self.check(int_id):
            try:
                response = client.stop_instances(
                    InstanceIds=[int_id]
                )
                waiter = client.get_waiter('instance_stopped')
                print("waiting for instance", int_id, "to shutdown")
                waiter.wait(InstanceIds=[int_id])
            except Exception as e:
                print '%10s'% (self.instance_name)
                print("failed %s to shutdown, exiting") % (int_id)
                print(str(e))
        else:
            print("self-check shows machine %s is enabled for enhanced networking already") % (int_id)
            exit()

    def mod_inst(self, int_id):
        client = self.client
        print ("modifying instance: " + int_id)
        reponse = client.modify_instance_attribute(
            InstanceId=int_id,
            Attribute='sriovNetSupport',
            Value='simple'
        )
        if self.check(int_id):
            try:
                self.start_inst(int_id)
                waiter = client.get_waiter('instance_status_ok')
                waiter.wait(
                    InstanceIds=[int_id],
                    Filters=[
                    {'Name': 'instanceStatus.reachability',
                    'Values': ['passed', 'failed']
                    }
                   ]
                )
            except Exception as e:
                print '%35s' % (self.instance_name)
                self.failed_int.update({self.instance_name:int_id})
                print(str(e))


    def start_inst(self, int_id):
        client = self.client
        print ("starting instance: " + int_id)
        response = client.start_instances(
              InstanceIds=[int_id]
        )
        self.succ_int.update({self.instance_name:int_id})
        print response
        
@staticmethod
def sanitize_dict(self, d):
       new_dict = {}
       for k, v in d.items():
         if v != None:
           new_dict[outcome] =self.to_safe(str(v))
       return new_dict
@staticmethod
def sanitize_list(self, seq):
       new_seq = []
       for d in seq:
          new_seq.append(self.sanitize_dict(d))
       return new_seq

class restore_cleanup():

    def __init__(self, minion_results, local, sltenv):
        minion_data = {}
        for k, v in minion_results.items():
            minions_data['hosts'].append(k)
        self.validate_host(minion_data, local)
        self.restore_host(minion_data, local, sltenv)

    def validate_host(self, minion_data, local):

        hosts = minion_data['hosts']
        healthcheck = local.cmd(hosts, 'test.ping',expr_form='list')
        print healthcheck

    def restore_host(self, minion_data, local, sltenv):
        #local = self.slt
        hosts = minion_data['hosts']
        restore_results = local.cmd(hosts, 'state.apply', ['scripts.cleanup_on_boot'], kwarg=dict(saltenv=sltenv) )
        print(restore_results)
        pretty_res(restore_results)



def splice(dict, check):
    return {k:v for k,v in dict.items() if v.startswith(check)}

def pretty_res(d, indent=0):
    if isinstance(d, str):
        print "Something isn't right:", d
        print "SALT returned failure, verify env_vars"
        exit()
    for key, value in d.items():
        if key=='result' or key=='changes':
            print'\t' * (indent+1), "results:", d['result']
            print'\t' * (indent+1), "comment:", d['comment']
            print'\t' * (indent+1), "changes:", d['changes']
            print '\n'
            return
        elif isinstance(value, dict):
            print '\t' * (indent+1) + str(key)
            pretty_res(value, indent+1)
#     else:
#       logging.debug(print '\t' * (indent+1) + str(key) + str(value))

def instance_supp(minion_data, local):
    '''Parsing out unsupported hosts from the provided list'''
    hosts = minion_data['hosts']
    int_value = local.cmd(hosts, 'grains.get', ['ec2:instance_type'],expr_form='list')
    val_check = ('m4','c4','c3','p2','x1','r4','r3','i2','d2','f1')
    return splice(int_value, val_check)


class enhanced_filter():
#consider creating an absract class
#__metaclass__ = ABCMeta

    def __init__(self):
        self.minions = {}
        self.minions['hosts'] = []
        self.minions['nodes'] = []
        self.minions['inst_id'] = {}
        self.minions['inst_type'] = {}
        self.sltenv = "dev"
        config = awsConfig()
        self.config = config
        set_profile = self.config.get_userdefined_host_profile('default')
        print "\nSelected Profile: ", set_profile
        #global self.ec2r, self.client
        find_profile_region = self.config.to_safe(set_profile)
        if self.config.has_config(find_profile_region):
            print "Region being used: ", self.config.has_config(find_profile_region)
            self.region = self.config.has_config(find_profile_region)
        else:
            self.region = 'us-east-1'
        print "\nSearching for profile and region in config:", set_profile
        print " if no profile is listed, filter will use 'default' region"
        print "\n\n"
        if set_profile in config.profiles:
            session = boto3.session.Session(profile_name=set_profile, region_name=self.region)
            self.ec2r = session.resource('ec2')
            self.client = session.client('ec2')
        print "Generating list of hosts\n"
        if self.config.has_config('hosts'):
            self.inv_hosts = self.config.hosts
        else:
            print "\nFAILED to compile host list\n"
            exit()
        print "hosts value: '%s'" % (self.inv_hosts)
        self.slt = salt.client.LocalClient()
        self.test_instance()
        print "completed instance enhanced networking filter check"
        print "supported hosts are -"
        print self.minions['nodes']
        if self.minions['nodes']:
            self.updategrub()
            self.get_instance_id()
        else:
            print "WARNING no instance listed supports enhanced network capabilities"
            exit()
        success, failed = aws_operations(self.minions['inst_id'], self.client)
        #self.minions['results'] = {}
        #success_nodes = self.minions['results']['success']
        #failed_nodes = self.minions['results']['failed']
        restore_cleanup(success, self.slt, self.sltenv)
        print(failed)

    def test_instance(self):
        local = self.slt
        test = local.cmd(self.inv_hosts, 'test.ping')
        print "\nTest PING\n", test
        for k,v in test.items():
            if v is True:
                self.minions['hosts'].append(k)
                self.minions['inst_type'] = instance_supp(self.minions, self.slt)
        for k in self.minions['inst_type']:
            self.minions['nodes'].append(k)

    def get_instance_id(self):
        local = self.slt
        hosts = self.minions['nodes']
        self.minions['inst_id'] = local.cmd(hosts, 'grains.get', ['ec2:instance_id'],expr_form='list')
        print "instance_id found for %s" % (self.minions['inst_id'])

    def updategrub(self):
        local = self.slt
        print "\nupdating GRUB for selected minions\n"
        hosts = self.minions['nodes']
        results = local.cmd(hosts, 'state.apply', ['scripts.enh_net_grub'], expr_form='list', kwarg=dict(saltenv=self.sltenv))
        print(results)
        pretty_res(results)

#    print "-- Nodes Reviewed --"
#    print minions['hosts']

#    print "-- Nodes Modified --"
#    print minions['nodes']


enhanced_filter()
