# -*- coding: utf-8 -*-
"""
This file contains modules which allows a salt-master to generate credentials for a pod instance and
installs said credentials on the instance's local storage.
"""

from __future__ import absolute_import, print_function, with_statement
import os
import yaml
import logging
log = logging.getLogger(__name__)

with open('/etc/salt/minion') as f:
    y = yaml.load(f)
    MASTER = y.get('id', None) if y else None
if MASTER is None:
    with open('/etc/salt/minion_id') as f:
        MASTER = f.read()
MASTER = MASTER.strip()


def get_master():
    return MASTER


def get_minions(tgt, tgt_type="compound", timeout=10):
    """Takes a salt target string and returns a Python list of minion ids."""
    tgt_flags = {
        "compound": "-C",
        "grains": "-G",
        "glob": "",
        "pcre": "-E",
        "list": "-L",
        "grain-pcre": "--grain-pcre",
        "nodegroup": "-N",
        "range": "-R",
        "pillar": "-I",
        "ipcidr": "-S",
    }
    tgt_flag = tgt_flags.get(tgt_type, '')
    cmd = "salt {tgt_flag} '{tgt}' -l quiet -t{timeout} test.ping --output txt | grep ': True'".format(
        tgt_flag=tgt_flag, tgt=tgt, timeout=timeout)
    stream = os.popen(cmd)
    minions = stream.readlines()
    minions = [minion.split(":")[0] for minion in minions]
    return minions
