# -*- coding: utf-8 -*-
"""
Modules for plm solr migration. 
These are expected to be invoked by the salt orchestration
called by the stepfunction.
"""

import os
import yaml
import time
import logging
import json

logger = logging.getLogger(__name__)


def getJoinedNodes(nodes):
    liveNodes = nodes['live_nodes'].split(',')
    joinedNodes = list(filter(
        lambda minion: minion.split('.')[0] not in
        nodes['old_nodes'], liveNodes,
    ))
    return joinedNodes


def checkMigrationStatus(raw_status):
    migration_status = raw_status.get('jobstatus', {})
    shards_status = raw_status.get('shards', {})
    try:
        migration_status = json.loads(migration_status)
        shards_status = json.loads(shards_status)
        res = {
            'state': migration_status.get('status', {}
                ).get('state', 'failed'),
        }
        socialmessage = shards_status.get('cluster', {}
            ).get('collections', {}).get('socialmessage', {}
            ).get('shards', {}).get('shard1', {}).get('replicas')
        directory = shards_status.get('cluster', {}
            ).get('collections', {}).get('directory', {}
            ).get('shards', {}).get('shard1', {}).get('replicas')
        room = shards_status.get('cluster', {}
            ).get('collections', {}).get('room', {}
            ).get('shards', {}).get('shard1', {}).get('replicas')
        
        shards={ 
            'socialmessage': list(filter( 
                lambda shard: 'plm-' in shard.get('node_name'),
                socialmessage.values())),
            'directory': list(filter( 
                lambda shard: 'plm-' in shard.get('node_name'),
                directory.values())),
            'room': list(filter( 
                lambda shard: 'plm-' in shard.get('node_name'),
                room.values())),
        }
        res.update({
            'socialmessage': len(list(filter(
                lambda shard: shard.get('state') != 'active',
                shards['socialmessage']))) == 0,
            'directory': len(list(filter(
                lambda shard: shard.get('state') != 'active',
                shards['directory'] ))) == 0,
            'room': len(list(filter(
                lambda shard: shard.get('state') != 'active',
                shards['room'] ))) == 0,
        })
    except Exception as e:
        __context__["retcode"] = 3
        logger.error(e)
        res = {
            'state': 'running', 'room': False,
            'directory': False, 'socialmessage': False,
        }
    return res
