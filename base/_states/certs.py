from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)


def _dict_diff(old_dict, new_dict, _level=0):
    if _level == 0:
        from copy import deepcopy
        old_dict = deepcopy(old_dict)
        new_dict = deepcopy(new_dict)

    common_keys = [k for k in old_dict.keys() if k in new_dict.keys()]
    for ck in common_keys:
        if old_dict[ck] == new_dict[ck]:
            del old_dict[ck]
            del new_dict[ck]
        elif type(old_dict[ck]) is dict and type(new_dict[ck]) is dict:
            _dict_diff(old_dict[ck], new_dict[ck], _level=_level+1)

    if _level == 0:
        return {
            'old': old_dict,
            'new': new_dict,
        } if old_dict or new_dict else {}


def order(name, cert_name, pod_name=None, domains=None, test=False, **kwargs):
    vault_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    new_cco = __salt__['certs.get_cert_chain_object'](
        cert_name, pod_name=pod_name, test=test)

    vault_info = dict(vault_cco) if vault_cco else {}
    new_info = dict(new_cco) if new_cco else {}
    changes = _dict_diff(vault_info, new_info)
    comment = ""
    if new_cco:
        if test:
            result = True
            comment = "Test certificate."
        else:
            if new_cco.is_deployable():
                result = True
            else:
                result = False
                comment = "Certificate is not deployable."
    else:
        result = False
        comment = "Could not find or generate certificate."
    return {
        'name': name,
        'comment': comment,
        'changes': changes,
        'result': result,
    }


def manage_pem_files(name, cert_name, file_path, pod_name=None, keys=[], **kwargs):
    return __salt__['certs.manage_pem_files'](name, cert_name, file_path, pod_name=pod_name, keys=keys, **kwargs)


def add_pem_to_certifi(name, cert_name, pod_name=None, CN=None):
    return __salt__['certs.add_pem_to_certifi'](name, cert_name, pod_name=pod_name, CN=CN)
