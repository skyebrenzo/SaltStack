# -*- coding: utf-8 -*-
"""
Shared modules for plm migration. 
These are expected to be invoked by the salt orchestration
called by the stepfunction.
"""

import os
import yaml
import time
import logging

import boto3

from salt.ext import six
import salt.utils.stringutils

logger = logging.getLogger(__name__)
services = {
    'tomcat': 'tomcat',
    'hzc': 'hazelcast',
    'elk': 'elasticsearch',
    'solr': 'solr',
    'zk': 'zookeeper',
}


def get_session(profile):
    if isinstance(profile, six.string_types):
        _profile = __opts__[profile]
    elif isinstance(profile, dict):
        _profile = profile
    return boto3.session.Session(
        aws_access_key_id=_profile.get('keyid'),
        aws_secret_access_key=_profile.get('key'),
        region_name=_profile.get('region', 'us-east-1'),
    )


def update_node_list(podLogicalName, minions, cType, env):
    timeString = time.strftime("%y-%m-%d-%H:%M:%S", time.gmtime())
    pillarFile = "/srv/pillar/{0}/pods/{1}.sls".format(env, podLogicalName)
    try:
        with open(pillarFile, 'r') as f:
            pillarData = yaml.safe_load(f)
            os.rename(pillarFile, "{0}.{1}".format(pillarFile, timeString))
            if not isinstance(minions, list):
                minions = minions.split(',')
            pillarData[podLogicalName]['services'][services[cType]] = minions
        with open(pillarFile, 'w') as f:
            yaml.safe_dump(pillarData, f, encoding='utf-8')
    except Exception as e:
        __context__["retcode"] = 3
        logger.error(e)
    return


def get_new_active_minions(minions):
    new_minions = list(filter(
        lambda minion: minion not in
        minions['old'], minions['all']
    ))
    return new_minions


def get_minions_output(raw_minions):
    return [ minion.split(':')[0] for minion in raw_minions.split('\n') if minion.endswith(': True') ]


def get_accepted_minions(raw_minions):
    minions = raw_minions.split('Unaccepted Keys:\n')[1].split('\nKey for minion')[0]
    return minions.split('\n')


def upsert_r53_records(profile, record_sets, domain_name='symphony.com.',
                       is_private_hz=True):
    r53 = get_session(profile).client('route53')
    zones = r53.list_hosted_zones_by_name(DNSName=domain_name)
    if not zones or len(zones['HostedZones']) < 1:
        raise Exception('Could not find HZ to update')
    zone_id = zones['HostedZones'][0]['Id']
    change_batch = {
        'Comment': 'plm migration',
        'Changes': [
            {
                'Action': 'UPSERT',
                'ResourceRecordSet': {
                    'Name': "{}.symphony.com".format(record_set['minion_name']),
                    'Type': 'A',
                    'ResourceRecords': [{'Value': record_set['minion_ip']}],
                    'TTL': 60,
                },
            } for record_set in record_sets
        ],
    }
    r53.change_resource_record_sets(
        HostedZoneId=zone_id,
        ChangeBatch=change_batch,
    )
    return
