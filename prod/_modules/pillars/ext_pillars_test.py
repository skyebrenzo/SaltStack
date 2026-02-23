#!/usr/bin/env python

import logging

log = logging.getLogger(__name__)
logging.info('Started: ext_pillars_test')
logging.warning('Started: ext_pillars_test')
logging.error('Started: ext_pillars_test')

#try:
#    import ipcalc
#    EXT_PILLAR_TEST_LOADED = True
#except ImportError:
#    EXT_PILLAR_TEST_LOADED = False

def __init__( __opts__ ):
    # do some init work here

# This external pillar will be known as 'ext_pillars_test'
#__virtualname__ = 'ext_pillars_test'

#def __virtual__():
#    if EXT_PILLAR_TEST_LOADED:
#        return __virtualname__
#    return False

def __virtual__():
    return True

#def ext_pillar( minion_id, pillar, *args, **kwargs ):
def ext_pillar(minion_id, pillar, option):
    my_pillar = {'jjp2': 'set_from_ext_pillars_test'}

    # Do stuff

    return my_pillar

logging.info('Stopped: ext_pillars_test')
logging.warning('Stopped: ext_pillars_test')
logging.error('Stopped: ext_pillars_test')

