# -*- coding: utf-8 -*-
"""
Modules for plm zk migration.
These are expected to be invoked by the salt orchestration
called by the stepfunction.
"""

import os
import yaml
import time
import logging
import salt.client
import salt

logger = logging.getLogger(__name__)



def zk_normalize_ids(nodes):
    local = salt.client.LocalClient()
    if nodes is None:
        raise salt.exceptions.SaltInvocationError("Please specify minions list of zkhosts")
    nodes=sorted(nodes)
    for node in nodes:
        if node[-1].isdigit():
            __salt__['salt.execute'](node, 'grains.set', arg=('zk_id', node[-1]))
            __salt__['salt.execute'](nodes, 'grains.append', arg=('zookeeper', node),tgt_type='list')
            return(node,node[-1])
        else:
            print("Not a clustered node. Terminating")

def zk_normalize_grains(tgt, nodes):
    if nodes is None:
        raise salt.exceptions.SaltInvocationError("Please specify minions list of zkhosts")
    nodes.sort()
    for node in nodes:
        if node[-1].isdigit():
            res = __salt__['salt.execute'](tgt, 'grains.append', arg=('zookeeper', node),tgt_type='list')
            return res

def get_zkid(minion):
    local = salt.client.LocalClient()
    if minion is None:
        raise salt.exceptions.SaltInvocationError("Please specify minion in order to lookup grain")
    if minion:
        __opts__ = salt.config.minion_config('/etc/salt/minion')
        zk_id = local.cmd('minion','grains.get',arg=('zk_id'),tgt_type='list')
    return zk_id

def get_zknodes(minion):
    local = salt.client.LocalClient()
    if minion is None:
        raise salt.exceptions.SaltInvocationError("Please specify minion in order to lookup grain")
    if minion:
        __opts__ = salt.config.minion_config('/etc/salt/minion')
        zk_nodes = local.cmd('minion','grains.get',['zookeepers'],expr_form='list')
    return zk_nodes

def update_zk_node_list(podLogicalName, zkNodes, env):
    timeString = time.strftime("%y-%m-%d-%H:%M:%S", time.gmtime())
    pillarFile = "/srv/pillar/{0}/pods/{1}.sls".format(env, podLogicalName)
    try:
        with open(pillarFile, 'r') as f:
            pillarData = yaml.safe_load(f)
            os.rename(pillarFile, "{0}.{1}".format(pillarFile, timeString))
            if not isinstance(zkNodes, list):
                zkNodes = zkNodes.split(',')
            pillarData[podLogicalName]['services']['zookeeper'] = zkNodes
        with open(pillarFile, 'w') as f:
            yaml.safe_dump(pillarData, f, encoding='utf-8')
    except Exception as e:
        __context__["retcode"] = 3
        logger.error(e)
    return


def zk_health_check(raw):
    if isinstance(raw, list):
        for gloss in raw:
            if isinstance(gloss, dict):
                for x,y in gloss.items():
                    yy = y.split('\n')
                    v = [v for v in yy if v.digit()]
                return int(v[0])

def getNewActiveMinions(minions):
    new_minions = list(filter(
        lambda minion: minion not in
        minions['old'], minions['all']
    ))
    return new_minions


