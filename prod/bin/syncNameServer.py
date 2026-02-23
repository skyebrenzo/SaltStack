#!/usr/bin/env python2.7

import sys
sys.path.extend(['.', './lib', '../lib', '/srv/lib'])

import devops
import argparse
import datetime

# handle command line options
parser = argparse.ArgumentParser()
parser.add_argument('--debug', dest='debug', action='store_true', help='Debug Flag')
parser.add_argument('--region', dest='region', required=True, action='store', help='Region Name (e.g.: us-east-1)')
parser.add_argument('--pod', dest='pod', required=True, action='store', help='POD Name(s) (e.g.: all, dev, baml)')
parser.add_argument('--ipstype', dest='ipstype', default='private', action='store', help='IPs Type (default: private, public, both)')
parser.add_argument('--outfile', dest='outfile', help='Output File Name')
parser.set_defaults(debug=False)
args = parser.parse_args()
argsvars = vars(args)

print "starting..."
now = datetime.datetime.now()
print now.strftime("%Y-%m-%d %H:%M")

# call module function with options
devops.sync_nameserver(argsvars['debug'], argsvars['region'], argsvars['pod'], argsvars['ipstype'], argsvars['outfile'])

print "stopping..."
now = datetime.datetime.now()
print now.strftime("%Y-%m-%d %H:%M")

