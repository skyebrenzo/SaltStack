# Copyright 2015 Symphony, Inc. or its affiliates.
# All Rights Reserved.
#
# Author: jerome
#
"""
DEVOPS
----
Modules for DevOps
"""

import os
from sync_nameserver import SyncNameServer

__version__ = '1.1.0'

def sync_nameserver(debug=False, region='us-east-1', pod=None, ipstype=None, output_file=None):
    sn = SyncNameServer()
    sn.debug = debug
    sn.set_region(region)
    sn.set_pod(pod)
    sn.set_output_file(output_file)
    sn.do_process_ips(ipstype)

