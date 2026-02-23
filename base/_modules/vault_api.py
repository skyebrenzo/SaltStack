# -*- coding: utf-8 -*-
"""
This file contains modules which provides the base interface to Vault's HTTP API.
"""

from __future__ import absolute_import, print_function, with_statement
import urllib3
import json
import requests
import logging
log = logging.getLogger(__name__)


urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

try:
    from json.decoder import JSONDecodeError as JSONError
except:
    from exceptions import ValueError as JSONError


def _urljoin(*args):
    r = args[0]
    args = args[1:]
    for a in args:
        if r[-1] == '/' and a[0] == '/':
            r += a[1:]
        elif r[-1] != '/' and a[0] != '/':
            r += '/' + a
        else:
            r += a
    return r


def _request(path, data=None, require_token=True, vault_config=None):
    headers = {}
    vault_config = __salt__['vault_client_config.get_config'](
        require_token=require_token, vault_config=vault_config)
    vault_addr = vault_config['vault_addr']
    path = _urljoin(vault_addr, path)

    ca_path = vault_config['ca_path']

    if require_token:
        headers['X-Vault-Token'] = vault_config['auth']['client_token']

    log.debug({'function': __name__+'.'+'_request', 'path': path,
              'headers': headers, 'verify': ca_path, 'data': data, })
    if data:
        resp = requests.post(path, headers=headers, verify=ca_path, json=data)
    else:
        resp = requests.get(path, headers=headers, verify=ca_path)

    return resp


def _vrequest(path, data=None, require_token=True, vault_config=None):
    path = _urljoin('v1', path)
    resp = _request(path, data=data, require_token=require_token,
                    vault_config=vault_config)
    status = True if resp.status_code in range(200, 300) else False
    content = resp.text
    try:
        ret = json.loads(content)
        ret_data = ret.get('data', None)
        ret = ret_data if ret_data else ret
    except JSONError as e:
        ret = content
    return status, ret

###############################################################################
# BASIC
###############################################################################


def get(vault_path, vault_config=None):
    return _vrequest(vault_path, vault_config=vault_config)


def post(vault_path, data, vault_config=None):
    data = {
        "data": data,
    }
    return _vrequest(vault_path, data, vault_config=vault_config)


def post_json(vault_path, json_str, vault_config=None):
    data = json.loads(json_str)
    return post(vault_path, data, vault_config)

###############################################################################
# POLICY
###############################################################################


def policy_describe(policy_name, vault_config=None):
    path = _urljoin('sys/policy/', policy_name)
    return _vrequest(path, vault_config=vault_config)


def policy_put(policy_name, policy_doc, vault_config=None):
    path = _urljoin('sys/policy/', policy_name)
    return _vrequest(path, data={'policy': policy_doc}, vault_config=vault_config)

###############################################################################
# SECRETS ENGINES
###############################################################################


def secrets_describe(name, vault_config=None):
    path = _urljoin('sys/mounts/', name, '/tune')
    return _vrequest(path, vault_config=vault_config)


def secrets_enable(name, engine, vault_config=None):
    path = _urljoin('sys/mounts/', name)
    data = {
        'type': engine,
    }
    return _vrequest(path, data=data, vault_config=vault_config)


def auth_describe(auth_path, vault_config=None):
    auth_path = _urljoin('auth', auth_path)
    return secrets_describe(auth_path, vault_config=vault_config)


def auth_enable(auth_path, auth_type, vault_config=None):
    path = _urljoin('sys/auth/', auth_path)
    data = {
        'type': auth_type,
    }
    return _vrequest(path, data=data, vault_config=vault_config)

###############################################################################
# AUTH
###############################################################################


def auth_list(vault_config=None):
    path = 'sys/auth'
    return _vrequest(path, vault_config=vault_config)


def auth_accessor(auth_path, vault_config=None):
    status, data = auth_list(vault_config=vault_config)
    key = auth_path+'/'
    if status and key in data:
        return True, data[key]['accessor']
    return False, data

###############################################################################
# USERPASS
###############################################################################


def userpass_get(auth_path, username, vault_config=None):
    path = _urljoin('auth', auth_path, 'users', username)
    return _vrequest(path, vault_config=vault_config)


def userpass_create_update(auth_path, username, password, vault_config=None):
    path = _urljoin('auth', auth_path, 'users', username)
    data = {
        'password': password
    }
    return _vrequest(path, data=data, vault_config=vault_config)


def userpass_login(auth_path, username, password, vault_config=None):
    path = _urljoin('auth', auth_path, 'login', username)
    data = {
        'password': password
    }
    return _vrequest(path, data=data, require_token=False, vault_config=vault_config)

###############################################################################
# IDENTITY / ENTITY
###############################################################################


def identity_entity_get(entity_name, vault_config=None):
    path = _urljoin('identity/entity/name', entity_name)
    return _vrequest(path, vault_config=vault_config)


def identity_entity_get_id(entity_name, vault_config=None):
    status, data = identity_entity_get(entity_name, vault_config=vault_config)
    if status:
        return True, data['data']['id']
    return False, data


def identity_entity_create(entity_name, policies, metadata, vault_config=None):
    # policies is list
    # metadata is dict
    path = 'identity/entity'
    data = {
        'name': entity_name,
        'policies': policies,
        'metadata': metadata,
    }
    return _vrequest(path, data=data, vault_config=vault_config)


def identity_entity_update(entity_id, entity_name, policies, metadata, vault_config=None):
    # policies is list
    # metadata is dict
    path = _urljoin('identity/entity/id', entity_id)
    data = {
        'name': entity_name,
        'policies': policies,
        'metadata': metadata,
    }
    return _vrequest(path, data=data, vault_config=vault_config)


def identity_entity_alias_get(entity_alias_id, vault_config=None):
    path = _urljoin('identity/entity-alias/id', entity_alias_id)
    return _vrequest(path, vault_config=vault_config)


def identity_entity_alias_create(entity_alias_name, entity_id, accessor, vault_config=None):
    path = 'identity/entity-alias'
    data = {
        'name': entity_alias_name,
        'canonical_id': entity_id,
        'mount_accessor': accessor
    }
    return _vrequest(path, data=data, vault_config=vault_config)
