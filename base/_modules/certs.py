# -*- coding: utf-8 -*-
"""
This file contains modules which finds certificates from the filesystem, Vault, or orders new certificates
from Digicert.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
import os
import pwd
import grp
import stat
import shutil
import certifi
from datetime import datetime
from collections import defaultdict

from sym.certificates.cert_chain import Cert

log = logging.getLogger(__name__)


def get_cert_chain_object(cert_name, pod_name=None, domains=None, test=True):
    sources = __pillar__['vault']['certificates'].get(
        cert_name, {}).get('sources', ['certs_vault'])
    cco = None
    for source in sources:
        kwargs = {}
        if source in ['certs_digicert', 'certs_letsencrypt']:
            kwargs['test'] = test
        cco = __salt__['{source}.get_cert_chain_object'.format(
            source=source)](cert_name, pod_name=pod_name, **kwargs)
        if cco is not None and cco.is_deployable(60):
            break
    if cco is None:
        raise Exception('Could not get a valid certificate!')

    cco_vault = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    if cco_vault is None:
        raise Exception('Failed to upload certs to Vault!')
    return cco_vault


def get_cert_chain_info(cert_name, pod_name=None, domains=None, test=True):
    cco = get_cert_chain_object(
        cert_name, pod_name=pod_name, domains=domains, test=test)
    return cco.get_certs_info() if cco else "No certificate found!"


def get_cert_chain_pem(cert_name, pod_name=None, domains=None):
    return get_cert_chain_object(cert_name, pod_name=pod_name, domains=domains).get_cert_chain_pem()


def get_private_key_pem(cert_name, pod_name=None, domains=None):
    return get_cert_chain_object(cert_name, pod_name=pod_name, domains=domains).get_private_key_pem()


def get_certs_summary(cert_name, pod_name=None, domains=None):
    try:
        return get_cert_chain_object(cert_name, pod_name=pod_name, domains=domains).get_certs_summary()
    except Exception as e:
        if str(e) == "Could not get a valid certificate!":
            return "Cert not found. If this is a customer cert, then customer is not using this cert. Or the cert is missing."
        raise e

def get_certs_summary_for_all_pods(cert_name, env):
    pod_names = __salt__['cmdb.get_pod_names'](env=env)
    summaries = {}
    for pod_name in pod_names:
        try:
            summary = get_certs_summary(cert_name, pod_name=pod_name)
        except:
            summary = None
        summaries[pod_name] = summary
    return summaries


def _get_file_user_group(path):
    stat_info = os.stat(path)
    uid = stat_info.st_uid
    gid = stat_info.st_gid
    user = pwd.getpwuid(uid)[0]
    group = grp.getgrgid(gid)[0]
    return (user, group)


def _chown(path, user=None, group=None):
    uid = pwd.getpwnam(user).pw_uid if user else -1
    gid = grp.getgrnam(group).gr_gid if group else -1
    os.chown(path, uid, gid)


def _get_file_mode(path):
    return oct(stat.S_IMODE(os.lstat(path).st_mode))[1:].lstrip('o')


def _chmod(path, mode):
    mode_oct = int(str(mode), 8)
    os.chmod(path, mode_oct)


def manage_pem_files(name, cert_name, file_path, pod_name=None, keys=[], **kwargs):
    changes = defaultdict(dict)

    test = __opts__.get('test', False)
    new_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    if new_cco is None:
        return {
            'name': name,
            'changes': changes,
            'result': False,
            'comment': 'Failed to get certificate from Vault',
        }
    new_file_contents = ""
    for key in keys:
        if key == "ca_chain":
            CN = kwargs.get('CN', None)
            if CN is None:
                new_file_contents += new_cco.get_ca_chain_pem()
            else:
                try:
                    co = next(co for co in new_cco.get_ca_certificates() if co.get_subject()["CN"] == CN)
                    new_file_contents += co.export_cert_pem()
                except StopIteration:
                    return {
                        'name': name,
                        'changes': changes,
                        'result': False,
                        'comment': 'Failed to find CN {} in cert {} key!'.format(CN, key),
                    }
        elif key == "key":
            new_file_contents += new_cco.get_private_key_pem()
        elif key == "cert":
            new_file_contents += new_cco.get_cert_pem()
        else:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': 'Failed to find key {} in Vault!'.format(key),
            }

    if os.path.isfile(file_path):
        try:
            with open(file_path, 'r') as f:
                old_file_contents = f.read()
        except Exception as e:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': e.message,
            }
        if old_file_contents != new_file_contents:
            changes['old']['file'] = 'Existing file updated.'
            changes['new']['file'] = 'Existing file updated.'

        try:
            old_file_mode = _get_file_mode(file_path)
            old_file_user, old_file_group = _get_file_user_group(file_path)
        except Exception as e:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': e.message,
            }
        new_file_mode = str(kwargs.get('mode', old_file_mode))
        new_file_user = kwargs.get('user', old_file_user)
        new_file_group = kwargs.get('group', old_file_group)
        if new_file_mode and old_file_mode != new_file_mode:
            changes['old']['mode'] = old_file_mode
            changes['new']['mode'] = new_file_mode
        if new_file_user and old_file_user != new_file_user:
            changes['old']['user'] = old_file_user
            changes['new']['user'] = new_file_user
        if new_file_group and old_file_group != new_file_group:
            changes['old']['group'] = old_file_group
            changes['new']['group'] = new_file_group
    else:
        old_file_contents = None
        old_file_mode = None
        old_file_user = None
        old_file_group = None
        changes['old']['file'] = 'File does not exist.'
        changes['new']['file'] = 'New file.'
        new_file_mode = str(kwargs.get('mode', None))
        new_file_user = kwargs.get('user', None)
        new_file_group = kwargs.get('group', None)
        if new_file_mode:
            changes['new']['mode'] = new_file_mode
        if new_file_user:
            changes['new']['user'] = new_file_user
        if new_file_group:
            changes['new']['group'] = new_file_group
    
    
    if not test:
        try:
            if os.path.isfile(file_path):
                shutil.copy2(file_path, file_path + ".bak.{}".format(datetime.now().isoformat()))
            with open(file_path, 'w') as f:
                f.write(new_file_contents)
        except Exception as e:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': e.message,
            }

        if new_file_mode and old_file_mode != new_file_mode:
            _chmod(file_path, new_file_mode)
        if new_file_user and old_file_user != new_file_user:
            _chown(file_path, user=new_file_user)
        if new_file_group and old_file_group != new_file_group:
            _chown(file_path, group=new_file_group)

        return {
            'name': name,
            'changes': changes,
            'result': True,
            'comment': 'Certificate updated in {}'.format(file_path),
        }
    else:
        return {
            'name': name,
            'changes': changes,
            'result': None,
            'comment': 'Test mode, certificate would have been updated in {}'.format(file_path),
        }


def add_pem_to_certifi(name, cert_name, pod_name=None, CN=None):
    changes = defaultdict(dict)

    test = __opts__.get('test', False)
    try:
        new_cco = __salt__['certs_vault.get_cert_chain_object'](
            cert_name, pod_name=pod_name)
    except:
        new_cco = None
    if new_cco is not None and len(new_cco.get_ca_certificates())!=0:
        if CN is None:
            new_co = new_cco.get_ca_certificates()[-1]
        else:
            try:
                new_co = next(co for co in new_cco.get_ca_certificates() if co.get_subject()["CN"] == CN)
            except StopIteration:
                return {
                    'name': name,
                    'changes': changes,
                    'result': False,
                    'comment': 'Failed to find CN {} in cert {} key!'.format(CN, cert_name),
                }
    else:
        new_co = __salt__['certs_vault.get_cert_object'](
            cert_name, pod_name=pod_name)
        if new_co is None:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': 'Failed to get certificate from Vault',
            }

    from sym.certificates.cert_chain_utils import load_pem_file_to_pem_list
    file_path = certifi.where()
    if os.path.isfile(file_path):
        try:
            old_cos = load_pem_file_to_pem_list(file_path)
            old_cos.reverse()
            for old_co in old_cos:
                try:
                    old_co = Cert(old_co)
                    if new_co.get_summary() == old_co.get_summary():
                        return {
                            'name': name,
                            'changes': changes,
                            'result': True,
                            'comment': "Certificate already in file.",
                        }
                except Exception as e:
                    pass
        except Exception as e:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': e.message,
            }
        changes['old']['file'] = 'Certificate added to file.'
        changes['new']['file'] = 'Certificate added to file.'
    else:
        return {
            'name': name,
            'changes': changes,
            'result': False,
            'comment': "certifi file not found: {}".format(file_path),
        }

    if not test:
        try:
            shutil.copy2(file_path, file_path + ".bak.{}".format(datetime.now().isoformat()))
            with open(file_path, 'a') as f:
                f.write("\n")
                f.write(new_co.export_cert_pem())
        except Exception as e:
            return {
                'name': name,
                'changes': changes,
                'result': False,
                'comment': e.message,
            }

        return {
            'name': name,
            'changes': changes,
            'result': True,
            'comment': 'Certificate updated in {}'.format(file_path),
        }
    else:
        return {
            'name': name,
            'changes': changes,
            'result': None,
            'comment': 'Test mode, certificate would have been updated in {}'.format(file_path),
        }
