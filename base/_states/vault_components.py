# -*- coding: utf-8 -*-
"""
This file contains modules which creates and reconciles Vault assets to pre-defined Salt states.
"""

from __future__ import absolute_import, print_function, with_statement
import traceback
import logging
log = logging.getLogger(__name__)


def _enable(backend_path, backend_component, description, function_describe, function_enable, **kwargs):
    test = __opts__.get('test', False)

    result = False
    changes_old = {}
    changes_new = {}
    comment = ''

    vault_config = kwargs.get('vault_config', None)

    try:
        status, text = __salt__[function_describe](
            backend_path, vault_config=vault_config)
        if status:
            result = True
            comment = 'Backend {} exists.'.format(backend_path)
        else:
            changes_old = text

            if test:
                result = None
                changes_new = 'Backend {} would have been created.'.format(
                    backend_path)
            else:
                status, text = __salt__[function_enable](
                    backend_path, backend_component, vault_config=vault_config)
                if status:
                    result, changes_new = __salt__[function_describe](
                        backend_path, vault_config=vault_config)
                    comment = 'Created backend {}.'.format(backend_path)
                else:
                    result = False
                    changes_new = text
                    comment = "Failed to enable backend!"
    except Exception as e:
        comment += '\n\n' + traceback.format_exc()

    if changes_old or changes_new:
        changes = {
            backend_path: {
                'old': changes_old,
                'new': changes_new,
            }
        }
    else:
        changes = {}

    return {
        'name': backend_path,
        'result': result,
        'changes': changes,
        'comment': comment,
    }


def enable_secrets_engine(backend_path, backend_component, description, **kwargs):
    return _enable(backend_path, backend_component, description, 'vault_api.secrets_describe', 'vault_api.secrets_enable', **kwargs)


def enable_auth_method(backend_path, backend_component, description, **kwargs):
    return _enable(backend_path, backend_component, description, 'vault_api.auth_describe', 'vault_api.auth_enable', **kwargs)
