# -*- coding: utf-8 -*-
"""
This file contains state modules which are analogous to SaltStack's file.managed state module and enable
management of minion file assets.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)


def managed(name, vault_path, vault_key, **kwargs):
    return __salt__['vault_file.managed'](name, vault_path, vault_key, **kwargs)


def upload(vault_path, files, **kwargs):
    return __salt__['vault_file.upload'](vault_path, files, **kwargs)


def append(name, vault_path, vault_key, **kwargs):
    return __salt__['vault_file.append'](name, vault_path, vault_key, **kwargs)
