# -*- coding: utf-8 -*-
"""
This file contains Salt modules for getting and putting secrets into Vault.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
import json
import re
log = logging.getLogger(__name__)


def get_path(path, service=None, pod_name=None, env=None):
    store_name = 'secrets'
    store_name = __pillar__['vault']['secrets_engines'][store_name]['name']
    service = '' if service is None else service+'/'
    if pod_name is None:
        env = env if env is not None else __salt__['config.get']('env')
        path_list = [
            store_name,
            'data',
            env,
            service,
            path
        ]
    else:
        env = __salt__['cmdb.get_pod_env'](pod_name)
        path_list = [
            store_name,
            'data',
            env,
            'pods',
            pod_name,
            service,
            path
        ]
    return re.sub('//+', '/', '/'.join(path_list))


def get(path, default=None, pod_name=None, service=None, env=None, output=None, pillar=None):
    vault_path = get_path(path, service=service, pod_name=pod_name, env=env)
    status, data = __salt__['vault_api.get'](vault_path)
    if 'data' in data:
        data = data['data']
        if output == 'json':
            return json.dumps(data)
        else:
            return data
    elif pillar is not None:
        return __salt__['pillar.get'](pillar, default)
    elif default is not None:
        return default
    else:
        raise Exception("Secret not found!")


def put(data, path, service=None, pod_name=None, env=None):
    vault_path = get_path(path, service=service, pod_name=pod_name, env=env)
    return __salt__['vault_api.post'](vault_path, data)


def put_json(json, path, service=None, pod_name=None, env=None):
    vault_path = get_path(path, service=service, pod_name=pod_name, env=env)
    return __salt__['vault_api.post_json'](vault_path, json)


def copy(path1, path2, pod_name1=None, service1=None, env1=None, pod_name2=None, service2=None, env2=None):
    data = get(path1, pod_name=pod_name1, service=service1, env=env1)
    return put(path2, data, pod_name=pod_name2, service=service2, env=env2)


def put_from_pillar(pillar, path, service=None, pod_name=None, env=None):
    data = __salt__['pillar.get'](pillar)
    vault_path = get_path(path, service=service, pod_name=pod_name, env=env)
    return __salt__['vault_api.post'](vault_path, data)
