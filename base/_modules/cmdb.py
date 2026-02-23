# -*- coding: utf-8 -*-
"""
This file contains modules which retrieves and updates the CMDB MySQL pod datamodel database schema.
"""

from __future__ import absolute_import, print_function, with_statement
import yaml
import logging
import os
log = logging.getLogger(__name__)


def get_pod_names(env=None, cloud_provider=None, lifecycle='active'):
    """
    Get all pod names for a given env.

    Parameters
    ----------
    env: string
      One of dev, qa, stage, uat, prod
    lifecycle: string
      One of active, inactive, under-construction, sunsetting, sunsetted, parallel_pod

    Returns
    -------
    list
      All pod names for a given env.
    """
    if env is None:
        env = __salt__['grains.get']('env')
    select_column_list = [
        'pod_config.logical_name',
    ]
    where_dict = {
        'pod_config.env': env,
        'event.state_name': lifecycle,
    }
    if cloud_provider is not None:
        where_dict['pod_physical_info.provider'] = cloud_provider
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](env)
    records = db.select('es_main', 'V_PodAll_Partial',
                        select_column_list, where_dict=where_dict)

    return [r['pod_config.logical_name'] for r in records]


def get_pod_info(pod_name):
    """
    Get cert related pod information for a given pod_name.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    dict
      Various pod certificate metadata.

    Notes
    -----
    Validates pod vanity name when run from the Salt Master containing the pod's pillar file.
    """
    select_column_list = [
        'client.id',
        'event.state_type_id',
        'event.state_name',
        'event.update_timestamp',
        'client.full_name',
        'client.short_name',
        'client.create_timestamp',
        'client.update_timestamp',
        'pod_config.client_group',
        'pod_config.id',
        'pod_config.env',
        'pod_config.update_timestamp',
        'pod_config.create_timestamp',
        'pod_ids.env',
        'pod_ids.env_id',
        'pod_config.type',
        'pod_config.region',
        'pod_config.logical_name',
        'pod_config.logical_name_alias',
        'pod_config.instance_count',
        'pod_vanity_alloc.vanity',
        'pod_vanity_alloc.update_timestamp',
        'pod_vanity_alloc.create_timestamp',
        'pod_eula_type.name',
        'pod_sales_info.account',
        'pod_sales_info.update_timestamp',
        'pod_sales_info.create_timestamp',
        'pod_physical_info.region',
        'pod_physical_info.provider',
        'pod_physical_info.host_location',
        'pod_physical_info.topology',
        'pod_physical_info.account_name',
        'pod_physical_info.update_timestamp',
        'pod_physical_info.create_timestamp',
        'pod_ids.id',
        'pod_ids.external_id',
        'pod_ids.internal_id',
        'pod_ids.dir_token_id',
        'dir_token_alloc.token',
        'dir_token_alloc.company_uid',
        'pod_ids.update_timestamp',
        'pod_ids.create_timestamp',
        'pod_cidr_alloc.cidr',
        'pod_cidr_alloc.pod_cidr_json',
        'pod_cidr_alloc.provider',
        'vpc.vpc_id',
        'vpc.region',
        'vpc.name',
        'acct.num',
        'acct.name',
    ]
    where_dict = {
        'pod_config.logical_name': pod_name
    }
    pod_env = get_pod_env(pod_name)
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env)
    records = db.select('es_main', 'V_PodAll_Partial',
                        select_column_list, where_dict=where_dict)

    pod_info = None
    for r in records:
        if pod_info is None:
            pod_info = r
        else:
            raise Exception('More than 1 records exists for given pod name!')

    _check_pod_vanity_name(pod_name, pod_info['pod_vanity_alloc.vanity'])

    return pod_info


def _check_pod_vanity_name(pod_name, vanity_name):
    pod_env = get_pod_env(pod_name)
    pod_pillar_path = '/srv/pillar/{pod_env}/pods/{pod_name}.sls'.format(
        pod_env=pod_env, pod_name=pod_name)
    log.debug('####' + pod_pillar_path)
    if os.path.isfile(pod_pillar_path):
        with open(pod_pillar_path, 'r') as f:
            pillar = yaml.load(f)
            log.debug(pillar[pod_name])

        if pod_name in pillar:
            pillar = pillar[pod_name]
            if 'vanity_name' in pillar:
                pillar_vanity = pillar['vanity_name']
                if pillar_vanity != vanity_name:
                    raise Exception('Pillar vanity_name {} does not match pod datamodel vanity name {}!'.format(
                        pillar_vanity, vanity_name))


def get_pod_env(pod_name):
    envs = ['prod', 'uat', 'stage', 'qa', 'dev']
    for env in envs:
        if '-{env}-'.format(env=env) in pod_name:
            return env
    raise Exception('The pod_name does not contain env of pod!')


def get_pod_vanity_name(pod_name):
    """
    Looks up vanity name for a given pod_name.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    string
      The pod's vanity name.
    """
    return get_pod_info(pod_name)['pod_vanity_alloc.vanity']


def get_pod_vanity_names(*pod_names):
    """
    A useful wrapper to look up several pod vanity names.

    Parameters
    ----------
    **pod_names : string
      Variable length argument list of pod_names such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    dict
      Mapping of key pod_name to value vanity_name.
    """
    if len(pod_names) == 0:
        raise Exception('Must specify at least one pod_name!')
    pod_vanity_names = {}
    for pod_name in pod_names:
        pod_vanity_names[pod_name] = get_pod_vanity_name(pod_name)
    return pod_vanity_names


def get_client_by_short_name(pod_env, short_name):
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env)
    select_column_list = ['id', 'short_name', 'full_name']
    where_dict = {
        'short_name': short_name,
    }
    return next(db.select('es_main', 'client', select_column_list, where_dict))
