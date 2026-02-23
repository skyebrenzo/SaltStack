# -*- coding: utf-8 -*-
"""
This file contains modules storing and retrieving certificates in Vault.
"""

from __future__ import absolute_import, print_function, with_statement
from sym.certificates.utils import load_pem_files_to_cert_chain_object
from sym.certificates.cert_chain import CertChain, Cert
import logging
log = logging.getLogger(__name__)


def get_cert_vault_path(cert_name, pod_name=None):
    certs_store_name = __pillar__[
        'vault']['secrets_engines']['certificates']['name']
    if pod_name is None:
        env = __salt__['config.get']('env')
        return '{certs_store_name}/data/{env}/pods-common/{cert_name}'.format(certs_store_name=certs_store_name, env=env, cert_name=cert_name)
    else:
        env = __salt__['cmdb.get_pod_env'](pod_name)
        return '{certs_store_name}/data/{env}/pods/{pod_name}/{cert_name}'.format(certs_store_name=certs_store_name, env=env, pod_name=pod_name, cert_name=cert_name)


def _cert_chain_object_to_kv(cco):
    """
    Returns cert chain and private key, along with the source of the certs.

    This KV forms the data which gets stored in Vault.
    """
    certificate = cco.get_certificate()
    private_key = certificate.get_private_key()
    if private_key is None:
        raise Exception('Private key not found or does not match!')
    kv = {
        'ca_chain': cco.get_ca_chain_pem(),
        'cert': cco.get_cert_pem(),
        'key': private_key.export_pem(),

        'subject': certificate.subject,
        'issuer': certificate.issuer,
        'notBefore': certificate.get_not_before().isoformat(),
        'notAfter': certificate.get_not_after().isoformat(),
        'subjectAltName': certificate.extensions.get('subjectAltName', ''),
    }
    if 'source' in cco.params:
        kv['source'] = cco.params['source']
    return kv


def _get_cert_kv(cert_name, pod_name=None):
    cert_vault_path = get_cert_vault_path(cert_name, pod_name=pod_name)
    status, kv = __salt__['vault_api.get'](cert_vault_path)
    return kv['data'] if status else None


def get_cert_chain_object(cert_name, pod_name=None):
    """
    Function which looks in Vault for the public certificate of a pod having the name cert_name.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    certs_utils.py CertChain object.
    """
    kv = _get_cert_kv(cert_name, pod_name=pod_name)
    if kv is None:
        return None
    params = __salt__['certs_utils.get_cert_chain_params'](
        cert_name, pod_name=pod_name)
    params['source'] = kv.get('source', '')
    cco = CertChain(**params)
    cco.load_pems(kv.get('cert', ''))
    cco.load_pems(kv.get('ca_chain', ''))
    cco.load_pems(kv.get('key', ''))
    return cco


def get_cert_object(cert_name, pod_name=None):
    """
    Function which looks in Vault for the public certificate of a pod having the name cert_name.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    certs_utils.py CertChain object.
    """
    kv = _get_cert_kv(cert_name, pod_name=pod_name)
    if kv is None:
        return None
    co = Cert(kv.get('cert', ''))
    return co


def get_cert_chain_info(cert_name, pod_name=None):
    """
    User callable function which takes a pod name and returns useful cert information, as well as validation.
    """
    cco = get_cert_chain_object(cert_name, pod_name=pod_name)
    return cco.get_certs_info() if cco else "No certificate found!"


def get_cert_chain_pem(cert_name, pod_name=None):
    return get_cert_chain_object(cert_name, pod_name=pod_name).get_cert_chain_pem()


def get_private_key_pem(cert_name, pod_name=None):
    return get_cert_chain_object(cert_name, pod_name=pod_name).get_private_key_pem()


def upload_cert_chain_object(cert_chain_object, cert_name, pod_name=None):
    kv = _cert_chain_object_to_kv(cert_chain_object)
    path = get_cert_vault_path(cert_name, pod_name=pod_name)
    return __salt__['vault_api.post'](path, kv)

def upload_pem_files(cert_name, *args, **kwargs):
    force_upload = kwargs.get('force_upload', False)
    pod_name = kwargs.get('pod_name', None)
    cert_chain_object = load_pem_files_to_cert_chain_object(*args)
    existing_cco = get_cert_chain_object(cert_name, pod_name=pod_name)

    if existing_cco and not force_upload:
        existing_san = existing_cco.get_certificate().get_san().get('DNS', []) 
        existing_san.sort() 
        new_san = cert_chain_object.get_certificate().get_san().get('DNS', [])
        new_san.sort()
        if existing_san != new_san:
            raise Exception('SAN list of the new certificate does not match with the existing certificate in Vault')

    kv = _cert_chain_object_to_kv(cert_chain_object)
    path = get_cert_vault_path(cert_name, pod_name=pod_name)
    return __salt__['vault_api.post'](path, kv)

def copy(cert_name_1, cert_name_2, pod_name_1=None, pod_name_2=None):
    cco = get_cert_chain_object(cert_name_1, pod_name=pod_name_1)
    upload_cert_chain_object(cco, cert_name_2, pod_name=pod_name_2)
    return get_cert_chain_info(cert_name_2, pod_name=pod_name_2)
