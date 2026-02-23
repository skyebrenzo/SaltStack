# -*- coding: utf-8 -*-
"""
This file contains modules which generates credentials and installs them to masters or minions.
"""

from __future__ import absolute_import, print_function, with_statement
import string
import random
import json
import logging
log = logging.getLogger(__name__)


def _randstr(length):
    chars = string.ascii_letters + string.digits
    return ''.join(random.choice(chars) for _ in range(length))


def _str_2_json(data):
    if type(data) is str:
        try:
            jdata = json.loads(data)
            return jdata
        except:
            pass
    return data

# TODO turn this into Salt State


def create_auth_identity_salt_master(env, hostname, vault_config=None):
    policies = ['salt-master-{env}'.format(env=env)]
    metadata = {
        'env': env,
    }
    ret = create_auth_identity_minion(
        hostname, policies, metadata, vault_config=vault_config)
    auth_path = ret['auth_path']
    password = ret['password']
    ret['install'] = __salt__['vault_client_config.write_config_userpass'](
        auth_path, hostname, password, vault_config=vault_config)
    return ret


def get_auth_identity_minion(hostname, vault_config=None):
    auth_path = 'userpass'

    # ACCESSOR
    status, accessor = __salt__['vault_api.auth_accessor'](
        auth_path, vault_config=vault_config)
    if status is False:
        raise Exception('Auth engine not found: {}'.format(auth_path))

    # USERPASS
    password = _randstr(15)
    status, data_userpass = __salt__['vault_api.userpass_get'](
        'userpass', hostname, vault_config=vault_config)

    # ENTITY
    status, data_entity = __salt__['vault_api.identity_entity_get'](
        hostname, vault_config=vault_config)
    if status is True:
        entity_id = data_entity['id']

    # ENTITY-ALIAS
    data_entity_alias = None
    aliases = data_entity['aliases']
    if aliases:
        for alias in aliases:
            if alias['mount_accessor'] == accessor and alias['name'] == hostname and alias['mount_path'] == 'auth/{}/'.format(auth_path):
                entity_alias_id = alias['id']
                status, data_entity_alias = __salt__['vault_api.identity_entity_alias_get'](
                    entity_alias_id, vault_config=vault_config)
                break

    return {
        'auth_path': auth_path,
        'metadata': None,
        'policies': None,
        'hostname': hostname,
        'password': password,
        'accessor': accessor,
        'userpass': data_userpass,
        'entity': data_entity,
        'entity_id': entity_id,
        'entity_alias': data_entity_alias,
    }


def create_auth_identity_minion(hostname, policies, metadata, vault_config=None):
    auth_path = 'userpass'

    # ACCESSOR
    status, accessor = __salt__['vault_api.auth_accessor'](
        auth_path, vault_config=vault_config)
    log.debug(vault_config)
    if status is False:
        raise Exception('Auth engine not found: {}'.format(auth_path))

    # USERPASS
    password = _randstr(15)
    status, data_userpass = __salt__['vault_api.userpass_create_update'](
        'userpass', hostname, password, vault_config=vault_config)
    status, data_userpass = __salt__['vault_api.userpass_get'](
        'userpass', hostname, vault_config=vault_config)

    # ENTITY
    status, data_entity = __salt__['vault_api.identity_entity_get'](
        hostname, vault_config=vault_config)
    if status is True:
        entity_id = data_entity['id']
        if data_entity['policies'] != policies or data_entity['metadata'] != metadata:
            status, data_entity = __salt__['vault_api.identity_entity_update'](
                entity_id, hostname, policies, metadata, vault_config=vault_config)
            if status is False:
                raise Exception('failed to update entity with id:' + entity_id)
    else:
        status, data_entity = __salt__['vault_api.identity_entity_create'](
            hostname, policies, metadata, vault_config=vault_config)
        entity_id = data_entity['id']

    # ENTITY-ALIAS
    data_entity_alias = None
    aliases = data_entity['aliases']
    if aliases:
        for alias in aliases:
            if alias['mount_accessor'] == accessor and alias['name'] == hostname and alias['mount_path'] == 'auth/{}/'.format(auth_path):
                entity_alias_id = alias['id']
                status, data_entity_alias = __salt__['vault_api.identity_entity_alias_get'](
                    entity_alias_id, vault_config=vault_config)
                break
    if data_entity_alias is None:
        status, data_entity_alias = __salt__['vault_api.identity_entity_alias_create'](
            hostname, entity_id, accessor, vault_config=vault_config)

    return {
        'auth_path': auth_path,
        'metadata': metadata,
        'policies': policies,
        'hostname': hostname,
        'password': password,
        'accessor': accessor,
        'userpass': data_userpass,
        'entity': data_entity,
        'entity_id': entity_id,
        'entity_alias': data_entity_alias,
    }
