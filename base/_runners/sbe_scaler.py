# -*- coding: utf-8 -*-
'''
SBE Node scaling runner
=======================

Add the following data to the master config file:

    sbe-scaler:
      keyid: 'XXXXX'
      key: 'YYYYYY'
      region: 'us-east-1'

Put the runner into salt://_runners/ and then run:

    sudo salt-run saltutil.sync_runners

To use the runner:

    sudo salt-run sbe_scaler.scale sbe-scaler instance=AWS_INSTANCE_ID count=1 timeout=600

    OR

    sudo salt-run sbe_scaler.scale sbe-scaler minion=MINION_ID count=1 timeout=600 drain=true
'''
from __future__ import absolute_import, print_function, unicode_literals

# Import python libs
import hashlib
import json
import logging
import os
import re

# Import Salt libs
from salt.exceptions import SaltInvocationError
from salt.ext import six
import salt.utils.cloud
import salt.utils.files
import salt.utils.stringutils
import salt.client
import salt.runner
import salt.wheel

# Import AWS libs
import boto3
from botocore.exceptions import ClientError

# Get logging started
log = logging.getLogger(__name__)

__virtualname__ = 'sbe_scaler'


DEFAULT_TIMEOUT = 600

USER_DATA_SCRIPT = """#!/bin/bash

sed -i.bak -e 's/^{old_name}./{new_name}./' /etc/hostname
hostname -b -F /etc/hostname
echo '{new_name}' > /etc/salt/minion_id

# echo 'master: x.x.x.x' > /etc/salt/minion.d/99-master-address.conf
# rm -f /etc/salt/pki/minion/minion_master.pub

cat > /etc/salt/pki/minion/minion.pem <<EOL
{priv_key}
EOL

cat > /etc/salt/pki/minion/minion.pub <<EOL
{pub_key}
EOL

service salt-minion restart

# Allow minion to restart (just to be sure that it doesn't run simultaneously with the command)
sleep 5

{command}
"""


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


def _dict_to_aws_tags(tags):
    """Convert a tag dictionary to a list of {'Key': ..., 'Value': ...} dicts."""
    return [{'Key': key, 'Value': value} for (key, value) in tags.items() if not key.startswith('aws:')]


def _aws_tags_to_dict(aws_tags):
    """Convert a list of {'Key': ..., 'Value': ...} dicts to dictionary."""
    return {x['Key']: x['Value'] for x in aws_tags if not x['Key'].startswith('aws:')}


def _pprint_json(data):
    """Pretty print an AWS data structure."""
    print(json.dumps(data, default=repr, indent=2))


def get_pillar(minion, saltenv=None):
    """
    Return pillar data for any minion even if it is not connected.

    CAVEAT: pillar data can depend on grains (although it is insecure),
    so master grains cache should be populated. If that is not the case,
    then this function should be changed to get pillar from remote minion.
    """
    # Inside of a runner, __salt__ references other runner modules (and not exec modules)
    return __salt__['pillar.show_pillar'](
        minion=minion,
        saltenv=saltenv,
        pillarenv=saltenv
    )


def _dict_to_aws_tags(tags_dict):
    return [{'Key': k, 'Value': v} for k, v in tags_dict.items()]


def create_image(session, ec2client, instance, timeout=None):
    """Create or return an existing AMI from an instance."""
    image_name = 'scaler-{}'.format(instance.id)
    timeout = timeout or DEFAULT_TIMEOUT
    max_attempts = (timeout // 15) or 1

    # Search for an existing AMI with the same name
    res = ec2client.describe_images(
        Filters=[
            {
                'Name': 'name',
                'Values': [image_name]
            },
            {
                'Name': 'state',
                'Values': ['available']
            },
        ]
    )

    if len(res.get('Images', [])):
        image_id = res['Images'][0]['ImageId']
        image = session.resource('ec2').Image(image_id)
        log.info("Found an existing AMI %s for instance %s", image_id, instance.id)
        return image

    log.info("Creating new AMI from instance %s", instance.id)
    image = instance.create_image(
        # Description, date, instance id
        NoReboot=True,
        Name='scaler-' + instance.id,
    )

    log.info("Waiting for AMI %s to be available", image.id)
    image_waiter = ec2client.get_waiter('image_available')
    image_waiter.config.max_attempts = max_attempts

    image_waiter.wait(
        ImageIds=[image.id],
        # WaiterConfig={'Delay': 15, 'MaxAttempts': 40} # only in newer SDK
    )
    return image


def create_instances(session, ec2client, image, old_instance, count=0, command=''):
    """Create new instances from an old instance and its image."""
    new_instances = []
    old_tags = _aws_tags_to_dict(old_instance.tags)
    old_name = old_tags['Name']

    # Create instances without waiting for them to be active
    for i in range(count):
        new_name = instance_new_name(old_name)
        log.info("Creating new instance %s from AMI %s", new_name, image.id)

        priv_key, pub_key = preseed_keys(new_name)

        if old_instance.iam_instance_profile:
            iam_instance_profile = {
                'Name': old_instance.iam_instance_profile['Arn'].split('/')[-1]
            }
        else:
            log.warning("Skipping instance profile because the old instance doesn't have one")
            iam_instance_profile = {}

        instances = session.resource('ec2').create_instances(
            ImageId=image.id,
            InstanceType=old_instance.instance_type,
            KeyName=old_instance.key_name,
            UserData=USER_DATA_SCRIPT.format(
                old_name=old_tags['Name'],
                new_name=new_name,
                priv_key=priv_key,
                pub_key=pub_key,
                command=command,
            ),
            MinCount=1,
            MaxCount=1,
            Monitoring={
                'Enabled': True
            },
            NetworkInterfaces=[{
                'DeviceIndex': 0,
                'SubnetId': old_instance.subnet_id,
                'Groups': [g['GroupId'] for g in old_instance.security_groups],
                'AssociatePublicIpAddress': True
            }],
            IamInstanceProfile=iam_instance_profile,
            #only in newer SDK
            TagSpecifications=[{
                'ResourceType': 'instance',
                'Tags': _dict_to_aws_tags(old_tags),
            }],
        )

        for inst in instances:
            tags = old_tags.copy()
            tags['Name'] = new_name
            old_name = tags['Name']

            response = ec2client.create_tags(
                Resources=[inst.id],
                Tags=_dict_to_aws_tags(tags)
            )
            new_instances.append(inst)
            log.info("Created and tagged new instance %s", inst.id)

    # Wait for all intances and allocate/assign Elastic IPs
    for inst in new_instances:
        inst.wait_until_running()
        eip = ec2client.allocate_address(Domain='vpc')
        ec2client.associate_address(
            AllocationId=eip['AllocationId'],
            InstanceId=inst.id,
        )
        log.info("Associate IP %s with instance %s", eip['PublicIp'], inst.id)

    return new_instances


def instance_new_name(old_instance):
    """Generate cloned instance name based on the original one."""
    if not isinstance(old_instance, six.string_types):
        # Replace with ValueError when porting to Lambda
        raise SaltInvocationError('Old instance name should be a string.')

    if old_instance.endswith('-all'):
        return '{}-2'.format(old_instance)

    nmatch = re.search('(\d+)$', old_instance)
    if not nmatch:
        # Replace with ValueError when porting to Lambda
        raise SaltInvocationError(
            "Old instance name '{}' doesn't end with a proper count".format(old_instance)
        )
    number = nmatch.group(1)
    return old_instance[:-len(number)] + str(int(number) + 1)


def preseed_keys(minion):
    """Generate minion keys and auto-accept the minion."""
    priv_key, pub_key = salt.utils.cloud.gen_keys()
    accepted_key = os.path.join(__opts__['pki_dir'], 'minions', minion)
    with salt.utils.files.fopen(accepted_key, 'w') as fp_:
        fp_.write(salt.utils.stringutils.to_str(pub_key))
    return priv_key, pub_key


def run_on_minion(minion, fun, arg=(), kwarg=None):
    """Run function on a specific minion."""
    client = salt.client.get_local_client(__opts__["conf_file"])
    return client.cmd(minion, fun, arg=arg, kwarg=kwarg)


def scale(profile, minion=None, instance=None, ami=None, count=0, saltenv=None, command="salt-call state.apply", drain=False, timeout=None):
    """Clone a minion (or AWS instance) multiple times."""
    session = _get_session(profile)
    ec2client = session.client('ec2')

    if minion:
        # TODO: maybe switch to http.query instead of cmd.run and curl
        ret = run_on_minion(minion, 'cmd.run', arg=['curl -s http://169.254.169.254/latest/meta-data/instance-id'])
        if ret:
            instance = ret[minion]

    # Get instance object
    old_instance = session.resource('ec2').Instance(instance)

    # stop nginx to drain the instance
    if drain:
        if minion is None:
            raise salt.exceptions.SaltInvocationError("Please also specify minion id in order to drain it")
        ret = run_on_minion(minion, 'service.stop', arg=['nginx'])
        if ret.get(minion) is not True:
            log.warning('Can not drain the minion: %s', ret)

    # Create/return an AMI, or use an existing one
    if ami:
        image = session.resource('ec2').Image(ami)
    else:
        image = create_image(session, ec2client, old_instance, timeout=timeout)

    # start nginx again
    if drain and minion:
        ret = run_on_minion(minion, 'service.start', arg=['nginx'])
        if ret.get(minion) is not True:
            log.warning('Can not undrain the minion: %s', ret)

    # Create new instances
    instances = create_instances(session, ec2client, image, old_instance, count=count, command=command)

    return [i.id for i in instances]
