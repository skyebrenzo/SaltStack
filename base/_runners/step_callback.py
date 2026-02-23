'''
Invoke a Step Function Callback
===============================
Add the following data to the master config file:
    sbe-scaler:
      keyid: 'XXXXX'
      key: 'YYYYYY'
      region: 'us-east-1'
Put the runner into salt://_runners/ and then run:
    sudo salt-run saltutil.sync_runners

To use the runner:
    sudo salt-run step_callback.send_success TOKEN '{}'
    OR
    sudo salt-run step_callback.send_failure TOKEN error='BLAH' cause='BLAH-BLAH'
===============================
'''

import hashlib
import json
import logging
import sys

from salt.ext import six
import salt.utils.stringutils

import boto3

# Get logging started
log = logging.getLogger(__name__)


def _get_profile(profile):
    """
    Read a cloud profile from master config.
    Based on salt.utils.boto3mod
    """
    if isinstance(profile, six.string_types):
        _profile = __opts__[profile]
    elif isinstance(profile, dict):
        _profile = profile
    key = _profile.get('key', None)
    keyid = _profile.get('keyid', None)
    region = _profile.get('region', None)
    label = 'boto3_{0}:'.format(profile)
    hash_string = region + keyid + key
    if six.PY3:
        hash_string = salt.utils.stringutils.to_bytes(hash_string)
    cxkey = label + hashlib.md5(hash_string).hexdigest()
    return (cxkey, region, key, keyid)


def _get_session(profile):
    """
    Return a boto connection for the service.
    Based on salt.utils.boto3mod
    """
    cxkey, region, key, keyid = _get_profile(profile)
    cxkey = cxkey + ':sess3'

    if cxkey in __context__:
        return __context__[cxkey]

    # TODO: check for valid region and auth credentials
    #       raise SaltInvocationError if something is missing
    session = boto3.session.Session(
        aws_access_key_id=keyid,
        aws_secret_access_key=key,
        region_name=region
    )
    __context__[cxkey] = session
    return session


def send_success(token, output=None, profile='pod-scaler'):
    sf = _get_session(profile).client('stepfunctions')
    return sf.send_task_success(taskToken=token, output=json.dumps(output or {}))


def send_failure(token, error=None, cause=None, profile='pod-scaler'):
    sf = _get_session(profile).client('stepfunctions')
    return sf.send_task_failure(taskToken=token, error=error or '', cause=cause or '')

