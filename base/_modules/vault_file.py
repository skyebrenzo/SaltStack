# -*- coding: utf-8 -*-
"""
This file contains modules which allow for the easy storage and retrieval of files into Vault.
"""

from __future__ import absolute_import, print_function, with_statement
import stat
import pwd
import base64
import grp
from datetime import datetime
import hashlib
import pprint
import traceback
import os
import requests
import json
import salt
import shutil
from sym.certificates.cert_chain import CertChain
import logging
log = logging.getLogger(__name__)


class LocalException(Exception):
    pass


def _urljoin(*args):
    r = args[0]
    args = args[1:]
    for a in args:
        if r[-1] == '/' and a[0] == '/':
            r += a[1:]
        elif r[-1] != '/' and a[0] != '/':
            r += '/' + a
        else:
            r += a
    return r


def _md5_file(path):
    with open(path, 'rb') as f:
        h = hashlib.md5()
        chunk = f.read(8192)
        while chunk:
            h.update(chunk)
            chunk = f.read(8192)
    return h.hexdigest()


def _md5_str(string):
    return hashlib.md5(string).hexdigest()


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


def managed(name, vault_path, vault_key, **kwargs):
    comment = ''
    # from Salt config or command line
    test = __opts__.get('test', False)
    replace = kwargs.get('replace', True)
    vault_config = kwargs.get('vault_config', None)
    encoding = kwargs.get('encoding', None)
    output = kwargs.get('output', None)
    jks_passphrase = kwargs.get('jks_passphrase', '')

    log.debug(("vault_config", vault_config))

    try:
        changes_old = {}
        changes_new = {}

        vault_status_code, vault_response = __salt__[
            'vault_api.get'](vault_path, vault_config=vault_config)

        if not vault_status_code:
            raise LocalException({
                'vault_path': vault_path,
                'vault_key': vault_key,
                'vault_status_code': vault_status_code,
                'vault_response': vault_response,
                'vault_config': vault_config,
            })

        vault_kv = vault_response['data']

        if type(vault_key) is list:
            secret_new = ""
            for vk in vault_key:
                secret_add = vault_kv[vk]
                secret_new += secret_add
            secret_new_md5 = _md5_str(secret_new)
        elif dict in vault_key.__class__.mro() and output == 'jks':
            cco = CertChain()

            key_cert = vault_key['cert']
            pem_cert = vault_kv[key_cert]
            cco.load_pems(pem_cert)
            if 'ca_chain' in vault_key:
                key_ca_chain = vault_key['ca_chain']
                pem_ca_chain = vault_kv[key_ca_chain]
                cco.load_pems(pem_ca_chain)
            key_private_key = vault_key['private_key']
            pem_private_key = vault_kv[key_private_key]
            cco.load_pems(pem_private_key)

            jks_name = kwargs.get('jks_name', '')
            jks_object = __salt__[
                'certs_jks.cert_chain_object_to_jks_object'](jks_name, cco)
            secret_new = __salt__['certs_jks.jks_object_to_jks_bin'](
                jks_object, passphrase=jks_passphrase)
            secret_new_md5 = __salt__['certs_jks.jks_object_md5'](jks_object)
        else:
            secret_new = vault_kv[vault_key]
            if encoding in ['base64', 'b64']:
                secret_new = base64.b64decode(secret_new)
            secret_new_md5 = _md5_str(secret_new)

        file_old_exists = os.path.exists(name)
        if file_old_exists:
            if output == 'jks':
                secret_old_md5 = __salt__['certs_jks.jks_path_md5'](
                    name, passphrase=jks_passphrase)
            else:
                secret_old_md5 = _md5_file(name)
        else:
            secret_old_md5 = None

        if file_old_exists:
            (user_old, group_old) = _get_file_user_group(name)
            mode_old = _get_file_mode(name)
        else:
            (user_old, group_old) = (None, None)
            mode_old = None

        if secret_old_md5 != secret_new_md5:
            if replace is True or (replace is False and file_old_exists is False):
                changes_old['md5'] = secret_old_md5
                changes_new['md5'] = secret_new_md5
            if test is False and (replace is True or (replace is False and file_old_exists is False)):
                if file_old_exists:
                    name_old = name + '.bak.' + datetime.now().strftime('%Y%m%dT%H%M%S')
                    os.rename(name, name_old)
                with open(name, 'wb') as f:
                    f.write(secret_new)
                    if file_old_exists:
                        _chown(name, user_old, group_old)
                        _chmod(name, mode_old)

        # set user and group
        user_new = kwargs.get('user', user_old)
        group_new = kwargs.get('group', group_old)
        if user_old != user_new or group_old != group_new:
            if user_old != user_new:
                changes_old['user'] = user_old
                changes_new['user'] = user_new
            if group_old != group_new:
                changes_old['group'] = group_old
                changes_new['group'] = group_new
            if test is False:
                _chown(name, user_new, group_new)
                (user_new_check, group_new_check) = _get_file_user_group(name)
                if user_new != user_new_check or group_new != group_new_check:
                    raise LocalException({
                        'reason': 'Could not set user or group',
                        'name': name,
                        'user_old': user_old,
                        'user_new': user_new,
                        'user_new_check': user_new_check,
                        'group_old': group_old,
                        'group_new': group_new,
                        'group_new_check': group_new_check,
                    })

        # set mode
        mode_new = str(kwargs.get('mode', mode_old or "644"))
        if mode_old != mode_new:
            changes_old['mode'] = mode_old
            changes_new['mode'] = mode_new
            if test is False:
                _chmod(name, mode_new)
                mode_new_check = _get_file_mode(name)
                if mode_new != mode_new_check:
                    raise LocalException({
                        'reason': 'Could not set mode',
                        'name': name,
                        'mode_old': mode_old,
                        'mode_new': mode_new,
                        'mode_new_check': mode_new_check,
                    })
    except LocalException as e:
        stacktrace = traceback.format_exc()
        result = False
        comment += '\n\n' + str(e.args)
    except Exception as e:
        stacktrace = traceback.format_exc()
        result = False
        comment += '\n\n' + str(e.args)
    else:
        # result is a success!
        stacktrace = None
        result = True
        comment = {
            'vault_status_code': vault_status_code,
        }
        if test and not changes_old and not changes_new:
            result = None

    if changes_old or changes_new:
        changes = {name: {
            'old': changes_old,
            'new': changes_new,
        }}
    else:
        changes = {}

    comment_formatted = pprint.pformat(comment, indent=2)
    if stacktrace is not None:
        comment_formatted += '\n\n' + stacktrace
    return {
        'name': name,
        'result': result,
        'changes': changes,
        'comment': comment_formatted,
    }


def upload(vault_path, files, **kwargs):
    # from Salt config or command line
    test = __opts__.get('test', False)
    vault_config = kwargs.get('vault_config', None)
    encoding = kwargs.get('encoding', None)

    log.debug(("vault_config", vault_config))

    comment = {}

    try:
        changes_old = {}
        changes_new = {}

        vault_status_code, vault_data = __salt__['vault_api.get'](
            vault_path, vault_config=vault_config)
        vault_kv_old = vault_data.get('data', {}) if type(
            vault_data) is dict else {}

        vault_kv_new = {}

        if not vault_status_code:
            comment['vault_path_old'] = 'Vault path does not already exist, will create new vault path.'

        for f in files:
            vault_key = f['vault_key']
            filename = f['filename']
            encoding = f.get('encoding', None)
            if encoding is None:
                with open(filename, 'r') as fh:
                    vault_kv_new[vault_key] = fh.read()
            elif encoding == 'base64':
                with open(filename, 'rb') as fh:
                    vault_kv_new[vault_key] = base64.b64encode(
                        fh.read()).decode('utf-8')

        changes_old = {
            k: hashlib.md5(v if type(v) is bytes else v.encode('utf-8')).hexdigest()
            for k, v in vault_kv_old.items()
        }

        changes_new = {
            k: hashlib.md5(v if type(v) is bytes else v.encode('utf-8')).hexdigest()
            for k, v in vault_kv_new.items()
        }

        if test:
            comment['test'] = 'No writes made!'
        else:
            vault_status_code, vault_return_data = __salt__[
                'vault_api.post'](vault_path, vault_kv_new)
            if not vault_status_code:
                raise LocalException({
                    'vault_status_code': vault_status_code,
                    'vault_response': vault_data,
                    'vault_config': vault_config,
                })
            comment['vault_status_code'] = vault_status_code
            comment['vault_return_data'] = vault_return_data

    except LocalException as e:
        stacktrace = traceback.format_exc()
        result = False
        comment.update(e.args[0])
    except Exception as e:
        stacktrace = traceback.format_exc()
        result = False
        comment.update(e.args[0])
    else:
        # result is a success!
        stacktrace = None
        result = True
        if test and not changes_old and not changes_new:
            result = None
    if changes_old or changes_new:
        changes = {vault_path: {
            'old': changes_old,
            'new': changes_new,
        }}
    else:
        changes = {}

    comment_formatted = pprint.pformat(comment, indent=2)
    if stacktrace is not None:
        comment_formatted += '\n\n' + stacktrace
    return {
        'name': vault_path,
        'result': result,
        'changes': changes,
        'comment': comment_formatted,
    }


def _text_at_file_position(text, file_desc):
    file_pos_0 = file_desc.tell()
    text_len = len(text)
    text_pos = 0
    while text_pos < text_len:
        chunk_size = text_len-text_pos if (text_len-text_pos < 1000) else 1000
        f_chunk = file_desc.read(chunk_size)
        t_chunk = text[text_pos:text_pos+chunk_size]
        if f_chunk == t_chunk:
            text_pos += chunk_size
            continue
        else:
            file_desc.seek(file_pos_0)
            return False
    file_desc.seek(file_pos_0)
    return True


def _search_file(text, filename):
    """
    Opens the file with filename and searches for given text in the file.

    Params:
      text: str
      filename: str

    Returns:
    True if the text is found in the file, False, otherwise.
    """
    if not os.path.exists(filename):
        return None
    with open(filename) as f:
        while True:
            val = _text_at_file_position(text, f)
            if val is True:
                return True
            line = f.readline()
            if not line:
                return False


def append(name, vault_path, vault_key, **kwargs):

    test = __opts__.get('test', False)
    comment = ''
    vault_config = kwargs.get('vault_config', None)
    encoding = kwargs.get('encoding', None)
    ret = {"name": name, "changes": {}, "result": False, "comment": ""}
    try:

        changes_old = {}
        changes_new = {}

        vault_status_code, vault_response = __salt__[
            'vault_api.get'](vault_path, vault_config=vault_config)

        if not vault_status_code:
            raise LocalException({
                'vault_path': vault_path,
                'vault_key': vault_key,
                'vault_status_code': vault_status_code,
                'vault_response': vault_response,
                'vault_config': vault_config,
            })

        vault_kv = vault_response['data']

        # --- vault key is string only
        secret_append = vault_kv[vault_key]

        file_old_exists = os.path.exists(name)
        if file_old_exists:
            secret_old_md5 = _md5_file(name)

            # check new line of end of file
            with open(name, 'rb+') as f:
                linesep = str.encode(os.linesep)
                try:
                    # check file is not empty file
                    f.seek(-len(linesep), os.SEEK_END)
                except Exception:
                    # is emptyfile => normal append
                    pass
                else:
                    # checking end of files is not newline ??
                    if str(f.read(len(linesep))) != str(linesep):
                        # add newline
                        f.write(linesep)
        else:
            secret_old_md5 = None

        if not _search_file(secret_append, name):
            with open(name, 'a+') as f:
                f.write(secret_append)

        secret_new_md5 = _md5_file(name)
        changes_old['md5'] = secret_old_md5
        changes_new['md5'] = secret_new_md5
        changes = {
            name: {
                'old': changes_old,
                'new': changes_new,
            }
        }

    except Exception as e:
        stacktrace = traceback.format_exc()
        log.error(e)
        result = False
        changes = {}
        comment += '\n\n' + str(e.args)
    else:
        stacktrace = None
        result = True
        comment = {
            'vault_status_code': vault_status_code,
        }
        if not changes_old and not changes_new:
            result = None

    comment_formatted = pprint.pformat(comment, indent=2)
    if stacktrace is not None:
        comment_formatted += '\n\n' + stacktrace
    return {
        'name': name,
        'result': result,
        'changes': changes,
        'comment': comment_formatted,
    }
