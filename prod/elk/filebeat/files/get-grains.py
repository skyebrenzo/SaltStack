#!/usr/bin/env python
'''
Gather Host details and parse host  configured for log collection
'''

import argparse
import ConfigParser
import json
import salt.client
import pprint
import sys
import os



#----------------------------------------------
# TO DO: verify outputs
# ----------------------------------------------



def __init__(self):

        self.slt = salt.client.LocalClient()
        self.test_instance()
        print "completed instance check"
        print "supported hosts are -"
        print self.minions['nodes']
        self.roles_list()
        self.parse_list()
        self.get_instance_id()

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


def splice(dict, check):
    return {k:v for k,v in dict.items() if v.startswith(check)}


    def roles_list(self):
        local = self.slt
        hosts = self.minions['nodes']
        soles_id = local.cmd(hosts, 'grains.get', ['sroles'],expr_form='list')
        stype_id = local.cmd(hosts, 'grains.get', ['stype'],expr_form='list')
        #tfix
        self.minions['soles'] = splice(soles_id,stype_id)
        print "instance_id found for %s" % (self.minions['soles'])

#build grains and additional Filters
#grab a filter list from remote repo; naming convention TBD
    def parse_list(self):
        local = self.slt
        print "\nselected minions\n"
        hosts = self.minions['nodes']
        results = local.cmd(hosts, 'state.apply', ['scripts.build_yaml'], expr_form='list', kwarg=dict(saltenv=self.sltenv))
        print(results)
        pretty_res(results)
