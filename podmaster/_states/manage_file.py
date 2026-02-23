import StringIO
import imp
import logging
import os
import shutil

import yaml


__opts__ = {}

log = logging.getLogger(__name__)

utils = imp.load_source('pod_utils', '/srv/lib/pods/pod_utils.py')

def top_pillar(name=None, pillar_dir_path=None, pod_env=None, overwrite_existing_keys=False):
    '''
    Manage the top.sls pillar of a environment.

    name
        The pod name
    pillar_dir_path
        The path of pillar dir
    pod_env
        The enviroment inside pillar dir
    overwrite_existing_keys
        If must overwrite top.sls key if it already exists
        default: False
    '''
    ret = {'name': name,
           'changes': {},
           'result': False,
           'comment': ''}

    key = 'G@env:{pod_env} and ( G@pod_name:{name} or G@pod_type:salt )'.format(pod_env=pod_env, name=name)
    pod_pillar_path = os.path.join(pillar_dir_path, pod_env, 'pods', name + '.sls')
    pillar_path = os.path.join(pillar_dir_path, pod_env, 'top.sls')
    pillar_path_bkp = pillar_path + '.bkp'

    log.warning('Test Mode - add .test extension to files')
    if __opts__['test']:
        shutil.copyfile(pillar_path, pillar_path + '.test')
        pillar_path += '.test'
        pillar_path_bkp += '.test'

    if not os.path.isfile(pillar_path):
        ret['comment'] = 'pillar file not found - {}'.format(pillar_path)
        return ret

    if not os.path.isfile(pod_pillar_path):
        ret['comment'] = 'pod pillar file not found - {}'.format(pod_pillar_path)
        return ret

    log.info('read {} file'.format(pillar_path))
    pillar_dict = yaml.load(file(pillar_path))

    key_exists = key in pillar_dict[pod_env]
    if not key_exists or (key_exists and overwrite_existing_keys):
        # create backup of top pillar file.
        shutil.copyfile(pillar_path, pillar_path_bkp)

        try:
            value = [
                { 'match': 'compound' },
                'pods.{}'.format(name)
            ]
            old_value = '' if not key_exists else pillar_dict[pod_env][key]
            pillar_dict[pod_env][key] = value
            ret['result'] = True
            ret['changes'] = {
                'old': {pod_env: {key: old_value}} if old_value else '',
                'new': {pod_env: {key: value}}
            }
            ret['comment'] = '{} file was changed'.format(pillar_path)

            # dumps as string to in-memory file
            outStream = StringIO.StringIO()
            yaml.safe_dump(pillar_dict, outStream, allow_unicode=True, default_flow_style=False)

            # replaces original file with its original contents plus the new key custom/new header
            log.info('write {} file'.format(pillar_path))
            header = ('#\n'
                      '# This file is now managed by saltstack.\n'
                      '# Actual content will be kept, but any comments will be lost.\n'
                      '#\n')
            with open(pillar_path, 'w') as f:
                f.write('{header}\n{content}'.format(header=header, content=outStream.getvalue()))

            # If running in Test Mode
            if __opts__['test']:
                log.warning('Test Mode - read and convert test file to dict')
                test_pillar_dict = yaml.load(file(pillar_path))

                msg = '{} adding key/value in {}'.format(
                    'SUCCESS' if test_pillar_dict[pod_env][key] == value else 'PROBLEM', pillar_path)
                ret['comment'] = '{}\n>>> {} <<<'.format(ret['comment'], msg)
                log.warning('Test Mode - {}'.format(msg))
        except Exception as e:
            log.error('An error occurred while managing the pillar file - {}'.format(e.message))
            shutil.copyfile(pillar_path_bkp, pillar_path)
            raise e
    else:
        ret['result'] = True
        ret['comment'] = 'key {} already exists and cannot be overwritten'.format(key)

    # If running in Test Mode
    if __opts__['test']:
        log.warning('Test Mode - remove test file')
        if os.path.isfile(pillar_path):
            os.remove(pillar_path)
        if os.path.isfile(pillar_path_bkp):
            os.remove(pillar_path_bkp)
        ret['result'] = None
        ret['comment'] = '{}\n*** CHANGES WILL BE REVERTED - RUNNING IN TEST MODE ***'.format(ret['comment'])

    return ret

def cryptsetup_pillar(name=None, pillar_dir_path=None, pod_env=None, overwrite_existing_keys=False):
    '''
    Manage the cryptsetup.sls pillar of a environment.

    name
        The pod name
    pillar_dir_path
        The path of pillar dir
    pod_env
        The enviroment inside pillar dir
    overwrite_existing_keys
        If must overwrite cryptosetup.sls key if it already exists
        default: False
    '''
    ret = {'name': name,
           'changes': {},
           'result': False,
           'comment': ''}

    key = name
    pillar_path = os.path.join(pillar_dir_path, pod_env, 'cryptsetup.sls')
    pillar_path_bkp = pillar_path + '.bkp'

    log.warning('Test Mode - add .test extension to files')
    if __opts__['test']:
        shutil.copyfile(pillar_path, pillar_path + '.test')
        pillar_path += '.test'
        pillar_path_bkp += '.test'

    if not os.path.isfile(pillar_path):
        ret['comment'] = 'pillar file not found - {}'.format(pillar_path)
        return ret

    log.info('read {} file'.format(pillar_path))
    pillar_dict = yaml.load(file(pillar_path))

    key_exists = key in pillar_dict['cryptsetup']['keys']
    if not key_exists or (key_exists and overwrite_existing_keys):
        # create backup of top pillar file.
        shutil.copyfile(pillar_path, pillar_path_bkp)

        try:
            value = utils.PodUtils().gen_simple_password_1(30)
            old_value = '' if not key_exists else pillar_dict['cryptsetup']['keys'][key]
            pillar_dict['cryptsetup']['keys'][key] = value
            ret['result'] = True
            ret['changes'] = {
                'old': {'cryptsetup': {'keys': {key: old_value}}} if old_value else '',
                'new': {'cryptsetup': {'keys': {key: value}}}
            }
            ret['comment'] = '{} file was changed'.format(pillar_path)

            # dumps as string to in-memory file
            outStream = StringIO.StringIO()
            yaml.safe_dump(pillar_dict, outStream, allow_unicode=True, default_flow_style=False)

            # replaces original file with its original contents plus the new key custom/new header
            log.info('write {} file'.format(pillar_path))
            header = ('#\n'
                      '# This file is now managed by saltstack.\n'
                      '# Actual content will be kept, but any comments will be lost.\n'
                      '#\n'
                      '# Use one key per pod. To transition from unique key per hostname\n'
                      '# use this command to allow either old or new key to work.\n'
                      '#\n'
                      '#   printf \'%s\\n\' "$oldPassword" "$newPassword" "$newPassword" | cryptsetup luksAddKey /dev/xvdf\n'
                      '#\n'
                      '# After transition old key can be luksRemoveKey.  This is good technique to rotate keys as well.\n'
                      '# and can be built into a salt state.\n'
                      '#\n'
                      '# watch out for special chars that up set yaml and unix command line\n')
            with open(pillar_path, 'w') as f:
                f.write('{header}\n{content}'.format(header=header, content=outStream.getvalue()))

            # If running in Test Mode
            if __opts__['test']:
                log.warning('Test Mode - read and convert test file to dict')
                test_pillar_dict = yaml.load(file(pillar_path))

                msg = '{} adding key/value in {}'.format(
                    'SUCCESS' if test_pillar_dict['cryptsetup']['keys'][key] == value else 'PROBLEM', pillar_path)
                ret['comment'] = '{}\n>>> {} <<<'.format(ret['comment'], msg)
                log.warning('Test Mode - {}'.format(msg))
        except Exception as e:
            log.error('An error occurred while managing the pillar file - {}'.format(e.message))
            shutil.copyfile(pillar_path_bkp, pillar_path)
            raise e
    else:
        ret['result'] = True
        ret['comment'] = 'key {} already exists and cannot be overwritten'.format(key)

    # If running in Test Mode
    if __opts__['test']:
        log.warning('Test Mode - remove test file')
        if os.path.isfile(pillar_path):
            os.remove(pillar_path)
        if os.path.isfile(pillar_path_bkp):
            os.remove(pillar_path_bkp)
        ret['result'] = None
        ret['comment'] = '{}\n*** CHANGES WILL BE REVERTED - RUNNING IN TEST MODE ***'.format(ret['comment'])

    return ret
