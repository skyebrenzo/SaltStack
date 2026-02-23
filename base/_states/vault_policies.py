# -*- coding: utf-8 -*-
"""
This file contains state modules which reconcile Vault policies to predefined state sls files.
"""

from __future__ import absolute_import, print_function, with_statement
import traceback
import logging
log = logging.getLogger(__name__)


class LocalException(Exception):
    pass


def _render(source, **kwargs):
    template = kwargs.get('template', None)
    if template:
        return __salt__['slsutil.renderer'](source, template, **kwargs.get('defaults', {}))
    elif template is None:
        saltenv = __opts__['saltenv']
        return __salt__['cp.get_file_str'](source, saltenv=saltenv)


def load(name, source, **kwargs):
    test = __opts__.get('test', False)

    vault_config = __pillar__.get('vault_config', None)

    result = False
    changes_old = {}
    changes_new = {}
    comment = ''

    try:
        status_old, changes_old = __salt__['vault_api.policy_describe'](
            name, vault_config=vault_config)
        rules_old = changes_old['rules'] if status_old else None

        rules_master = _render(source, **kwargs)

        if rules_master == rules_old:
            changes_old = None
            changes_new = None
            result = True
            comment = 'Vault policy up to date.'
        else:
            if test:
                result = None
                changes_new = rules_master
                comment = 'Vault policy would have been updated.'
            else:
                __salt__['vault_api.policy_put'](
                    name, rules_master, vault_config=vault_config)

                result, changes_new = __salt__['vault_api.policy_describe'](
                    name, vault_config=vault_config)
                if result and changes_new['rules'] == rules_master:
                    comment = 'Vault policy has been updated!'
                else:
                    comment = 'Failed to update policy!'

    except Exception as e:
        comment += '\n\n' + traceback.format_exc()

    if changes_old or changes_new:
        changes = {
            name: {
                'old': changes_old,
                'new': changes_new,
            }
        }
    else:
        changes = {}

    return {
        'name': name,
        'result': result,
        'changes': changes,
        'comment': comment,
    }
