# -*- coding: utf-8 -*-
"""
This file contains modules which allows a salt-master to generate credentials for a pod instance and
installs said credentials on the instance's local storage.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)

from six import string_types

def create_auth_identity_pod_instance(hostname, overwrite=False, vault_config=None):
  entity_old = __salt__['salt.execute'](hostname, 'vault_api.identity_entity_get', tgt_type='glob', arg=(hostname,))[hostname][1]
  entity_old = entity_old if type(entity_old) is dict else {}
  token_old = __salt__['salt.execute'](hostname, 'vault_client_config.get_token', tgt_type='glob')[hostname]
  log.debug('entity info: {}'.format(entity_old))
  log.debug('token info: {}'.format(token_old))
  policies_old = entity_old.get('policies', [])
  metadata_old = entity_old.get('metadata', {})

  master = __salt__['salt_infra.get_master']()
  policies = ['pod-instance']
  pod_name = __salt__['salt.execute'](hostname, 'grains.get', arg=['pod_name'])[hostname]
  pod_env = __salt__['salt.execute'](master, 'cmdb.get_pod_env', arg=[pod_name])[master]
  metadata = {
    'env': pod_env,
    'pod_name': pod_name,
  }
  log.debug("policies for {}: {}".format(hostname, policies))
  log.debug("metadata for {}: {}".format(hostname, metadata))
  if metadata==metadata_old and policies==policies_old and type(token_old) in string_types:
    return True
  # TODO: HACK - investigate why salt $MINION fails, but salt-call succeeds
  try:
    ret = __salt__['salt.cmd']('vault_auth.create_auth_identity_minion', hostname, policies, metadata, vault_config=vault_config, with_pillar=True)
  except:
    ret = __salt__['salt.execute'](master, 'vault_auth.create_auth_identity_minion', arg=(hostname, policies, metadata), kwarg={'vault_config': vault_config}, with_pillar=True)
    ret = ret[master]
  auth_path = ret['auth_path']
  password = ret['password']
  ret['install'] = __salt__['salt.execute'](hostname, 'vault_client_config.write_config_userpass', arg=(auth_path, hostname, password, ), tgt_type='glob')
  return ret
