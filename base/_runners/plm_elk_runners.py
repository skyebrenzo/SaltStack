# -*- coding: utf-8 -*-
"""
Modules for plm elk migration. 
These are expected to be invoked by the salt orchestration
called by the stepfunction.
"""

import os
import yaml
import time
import logging

logger = logging.getLogger(__name__)


def getJoinedNodes(nodes):
    liveNodes = nodes['live_nodes'].split(',')
    joinedNodes = list(filter(
        lambda minion: minion != '' and
        minion not in nodes['old_nodes'],
        liveNodes,
    ))
    return joinedNodes


def update_es_node_list(podLogicalName, esNodes, env):
    timeString = time.strftime("%y-%m-%d-%H:%M:%S", time.gmtime())
    pillarFile = "/srv/pillar/{0}/pods/{1}.sls".format(env, podLogicalName)
    try:
        with open(pillarFile, 'r') as f:
            pillarData = yaml.safe_load(f)
            os.rename(pillarFile, "{0}.{1}".format(pillarFile, timeString))
            if not isinstance(esNodes, list):
                esNodes = esNodes.split(',')
            pillarData[podLogicalName]['services']['elasticsearch'] = esNodes
        with open(pillarFile, 'w') as f:
            yaml.safe_dump(pillarData, f, encoding='utf-8')
    except Exception as e:
        __context__["retcode"] = 3
        logger.error(e)
    return


def checkHealth(healthMsg):
    try:
        if healthMsg['status'] != 'green':
            raise "cluster not healthy"
    except Exception as e:
        __context__["retcode"] = 3
        logger.error(e)
    return


def getNodesWithShards(raw):
    raw_nodes_with_shards = raw.split(' \n')
    nodes_with_shards = []
    for node in raw_nodes_with_shards:
        nodes_with_shards.extend(node.split(' '))
    return nodes_with_shards


def getNewActiveMinions(minions):
    new_minions = list(filter(
        lambda minion: minion not in
        minions['old'], minions['all']
    ))
    return new_minions
