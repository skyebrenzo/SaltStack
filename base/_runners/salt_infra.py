# -*- coding: utf-8 -*-
"""
This file contains modules which allows a salt-master to generate credentials for a pod instance and
installs said credentials on the instance's local storage.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)

import yaml
with open('/etc/salt/minion') as f:
  y = yaml.load(f)
  MASTER = y.get('id', None) if y else None
if MASTER is None:
  with open('/etc/salt/minion_id') as f:
    MASTER = f.read()
MASTER = MASTER.strip()

def get_master():
  return MASTER
