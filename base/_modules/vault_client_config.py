# -*- coding: utf-8 -*-
"""
This file contains modules which provide Vault connection configurations as well as generating a Vault token
from local credentials.
"""

from __future__ import absolute_import, print_function, with_statement
from six import string_types
import json
import os
import logging
log = logging.getLogger(__name__)


VAULT_AUTH_PATH = '/etc/vault/auth/'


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


def write_config(auth_path, data):
    if not os.path.isdir(VAULT_AUTH_PATH):
        os.makedirs(VAULT_AUTH_PATH)

    file_path = _urljoin(VAULT_AUTH_PATH, auth_path + '.json')
    with open(file_path, 'w') as f:
        json.dump(data, f)

    trust_ca_path = __salt__['pillar.get']('vault:ca_path', None)
    trust_ca = __salt__['pillar.get']('vault:ca', None)
    if trust_ca_path and trust_ca:
        tls_dir = os.path.dirname(trust_ca_path)
        if not os.path.isdir(tls_dir):
            os.makedirs(tls_dir)
        with open(trust_ca_path, 'w') as f:
            f.write(trust_ca)


def write_config_userpass(auth_path, username, password, vault_config=None):
    data = {
        'auth': {
            'method': 'userpass',
            'auth_path': auth_path,
            'username': username,
            'password': password,
        }
    }
    write_config(auth_path, data)
    return 'Write successful.'


def get_config(require_token=True, vault_config=None):
    auth_path = "userpass"

    ret = __salt__['pillar.get']('vault', {}).copy()
    if vault_config is not None:
        ret.update(vault_config)

    if require_token is False:
        return ret

    if 'auth' not in ret:
        file_path = _urljoin(VAULT_AUTH_PATH, auth_path + '.json')
        if os.path.isfile(file_path):
            with open(file_path, 'r') as f:
                ret.update(json.load(f))
        if 'auth' not in ret:
            ret['auth'] = {}

    auth = ret['auth']
    if 'token' not in auth:
        if auth.get('method', None) == 'userpass':
            login = __salt__['vault_api.userpass_login'](
                auth['auth_path'], auth['username'], auth['password'])
            if login[0] is True:
                auth.update(login[1]['auth'])
                auth['token'] = auth['client_token']
            else:
                log.debug(ret)
                raise Exception("Could not authenticate Vault userpass.")

    return ret


def get_token():
    try:
        return get_config()['auth']['token']
    except:
        return None


def is_token(retval):
    return isinstance(retval, string_types) and retval[1] == '.' and len(retval) > 20
