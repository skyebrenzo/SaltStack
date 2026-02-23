# -*- coding: utf-8 -*-
'''
Return data to local job cache and also send it to Splunk
Install:
1. Copy the file into salt://_returners
On Master:
2. Run `salt-run saltutil.sync_returners`

Configure as a job cache:
.. code-block:: yaml
    master_job_cache: splunk_return
    splunk_return:
      token: 'TOKEN'
      indexer: 'splunk-host.com'
      sourcetype: 'salt'
      index: 'salt_index'
      # Optional function/arg filter (only for jobs, not events)
      allow_functions:
        state.highstate:
          # null allows functions without args
          - null
        state.apply:
          &allow_states
          - null
          - pod.upgrade
        # The "allow_states" is a YAML anchor for more DRY configs
        state.sls: *allow_states

#Only for debugging purposes
Configure as an event returner:
.. code-block:: yaml
    event_return: splunk_return
    splunk_return:
      token: 'TOKEN'
      indexer: 'splunk-host.com'
      sourcetype: 'salt'
      index: 'salt_index'
'''
from __future__ import absolute_import, print_function, unicode_literals
import logging
import requests

# Import salt libs
import salt.loader
import salt.utils.json
import salt.returners
import salt.returners.splunk

log = logging.getLogger(__name__)

__virtualname__ = "splunk_return"


def _returners():
    """Load default returners (with caching)."""
    CTX = 'returners'
    if CTX not in __context__:
        returners = salt.loader.returners(__opts__, {})
        __context__[CTX] = returners
    return __context__[CTX]


def prep_jid(*args, **kwargs):
    return _returners()['local_cache.prep_jid'](*args, **kwargs)


def returner(ret):
    # Call the default local_cache returner
    result = _returners()['local_cache.returner'](ret)

    opts = _get_options()
    allowed = opts.get('allow_functions')

    # Always send the data if no filters are defined
    if allowed is None:
        _send_splunk(ret)
        return result

    # Check the function name
    fun = ret.get('fun')
    if fun not in allowed.keys():
        log.debug('Skip sending the "%s" function results', fun)
        return result

    # Check if the function without args is allowed
    fun_args = ret.get('fun_args', [])
    allowed_args = allowed[fun]
    if None in allowed_args and len(fun_args) == 0:
        _send_splunk(ret)
        return result

    # Check if at least one arg is allowed
    if not set(allowed_args).intersection(set(fun_args)):
        log.debug('Skip sending the "%s(%s)" function results', fun, ", ".join(fun_args))
        return result

    _send_splunk(ret)
    return result


def event_return(events):
    '''
    Return event data to remote Splunk server
    '''
    for event in events:
        _send_splunk(event)


def save_load(*args, **kwargs):
    return _returners()['local_cache.save_load'](*args, **kwargs)


def save_minions(*args, **kwargs):
    return _returners()['local_cache.save_minions'](*args, **kwargs)


def get_load(*args, **kwargs):
    return _returners()['local_cache.get_load'](*args, **kwargs)


def get_jid(*args, **kwargs):
    return _returners()['local_cache.get_jid'](*args, **kwargs)


def get_jids():
    return _returners()['local_cache.get_jids']()


def get_jids_filter(*args, **kwargs):
    return _returners()['local_cache.get_jids_filter'](*args, **kwargs)


def clean_old_jobs():
    return _returners()['local_cache.clean_old_jobs']()


def update_endtime(*args, **kwargs):
    return _returners()['local_cache.update_endtime'](*args, **kwargs)


def save_reg(*args, **kwargs):
    return _returners()['local_cache.save_reg'](*args, **kwargs)


def load_reg():
    return _returners()['local_cache.load_reg']()


def _get_options():
    attrs = {'token': 'token',
             'indexer': 'indexer',
             'sourcetype': 'sourcetype',
             'index': 'index',
             'allow_functions': 'allow_functions',
             }
    _options = salt.returners.get_returner_options(__virtualname__,
                                                   None,
                                                   attrs,
                                                   __salt__=__salt__,
                                                   __opts__=__opts__)
    return _options


def _send_splunk(event, index_override=None, sourcetype_override=None):
    '''
    Send the results to Splunk.
    Requires the Splunk HTTP Event Collector running on port 8088.
    This is available on Splunk Enterprise version 6.3 or higher.
    '''
    # Get Splunk Options
    opts = _get_options()
    log.debug(str('Options: %s'),  # future lint: disable=blacklisted-function
              salt.utils.json.dumps(opts))
    http_event_collector_key = opts['token']
    http_event_collector_host = opts['indexer']
    # Set up the collector
    splunk_event = salt.returners.splunk.http_event_collector(
        http_event_collector_key, http_event_collector_host
    )
    # init the payload
    payload = {}

    # Set up the event metadata
    if index_override is None:
        payload.update({"index": opts['index']})
    else:
        payload.update({"index": index_override})
    if sourcetype_override is None:
        payload.update({"sourcetype": opts['sourcetype']})
    else:
        payload.update({"index": sourcetype_override})

    # Add the event
    payload.update({"event": event})
    log.debug(str('Payload: %s'),  # future lint: disable=blacklisted-function
              salt.utils.json.dumps(payload))
    # Fire it off
    splunk_event.sendEvent(payload)
    return True
