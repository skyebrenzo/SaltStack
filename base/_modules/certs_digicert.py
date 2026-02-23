# -*- coding: utf-8 -*-
"""
This file contains modules that simplify DigiCert ordering and downloading ops.
"""
from __future__ import absolute_import, print_function, with_statement
import os
import json
import requests
import OpenSSL
import six
from sym.certificates.cert_chain import CertChain
import logging
from datetime import datetime
from time import sleep
import yaml
log = logging.getLogger(__name__)


def _gen_key_pair():
    """
    Generates a public and private RSA keypair.
    """
    key_pair = OpenSSL.crypto.PKey()
    key_pair.generate_key(OpenSSL.crypto.TYPE_RSA, 2048)
    return key_pair


def _gen_csr(domains, key_pair):
    """
    Generates a CSR for a given SAN list.
    """
    req = OpenSSL.crypto.X509Req()
    req.get_subject().CN = domains[0]
    if len(domains) > 1:
        domains = ', '.join(['DNS:' + cn for cn in domains]).encode('utf-8')
        req.add_extensions([OpenSSL.crypto.X509Extension(
            b"subjectAltName", False, domains)])
    req.set_pubkey(key_pair)
    req.sign(key_pair, 'sha256')
    csr = OpenSSL.crypto.dump_certificate_request(
        OpenSSL.crypto.FILETYPE_PEM, req)
    return csr


def _gen_order_request(orgid, domains, key_pair, root_g2=True):
    """
    Generates a DigiCert Order post data.
    """
    csr = _gen_csr(domains, key_pair)
    if root_g2:
        return {
            "certificate": {
                "common_name": domains[0],
                "dns_names": domains,
                "csr": csr.decode('utf-8'),
                "signature_hash": "sha256",
                "cert_validity": {
                    "days": 397,
                },
                "ca_cert_id": "A937018B9FAF6CC2", # DigiCert Global Root G2
                # curl -X GET  https://www.digicert.com/services/v2/product -H 'Content-Type: application/json' -H "X-DC-DEVKEY: $(salt-call secrets.get vendors/digicert/live --output=json | jq -r .local.headers[\"X-DC-DEVKEY\"])" | jq
            },
            "order_validity": {
                "days": 397,
            },
            "auto_renew": 0,
            "organization": {
                "id": orgid,
            },
        }
    else:
        return {
            "certificate": {
                "common_name": domains[0],
                "dns_names": domains,
                "csr": csr.decode('utf-8'),
                "organization_units": [
                    "SecOps",
                ],
                "signature_hash": "sha256",
            },
            "organization": {
                "id": orgid,
            },
            "validity_days": 397,
            "auto_renew": 0,
        }


def _gen_domains(pod_name):
    """
    Generates a list of SAN domains for a given pod.
    """
    vanity_name = __salt__['cmdb.get_pod_vanity_name'](pod_name)
    if vanity_name is None:
        raise Exception("Vanity name for pod {} is not set!".format(pod_name))
    return [
        '{}.symphony.com'.format(vanity_name),
        '{}-api.symphony.com'.format(vanity_name),
    ]


def _digicert_order(domains, key_pair, root_g2=True, test=False):
    """
    Orders a certificate from DigiCert.
    """
    test = 'test' if test else 'live'
    digicert_account = __salt__['secrets.get'](
        'vendors/digicert/{test}'.format(test=test))
    if type(domains) is str:
        domains = domains.split(',')

    order_request = _gen_order_request(
        digicert_account['orgid'], domains, key_pair, root_g2=root_g2)

    log.info(order_request)

    headers = digicert_account['headers']

    if root_g2:
        digicert_product = 'ssl_basic'
    elif '*.' in domains[0]:
        digicert_product = 'ssl_wildcard'
    elif len(domains) > 1:
        digicert_product = 'ssl_multi_domain'
    else:
        digicert_product = 'ssl_plus'
    digicert_url = 'https://www.digicert.com/services/v2/order/certificate/{digicert_product}'.format(
        digicert_product=digicert_product)
    response = requests.post(digicert_url, headers=headers, json=order_request)

    if int(response.status_code/100) != 2:
        msg = "Error requesting new cert with domains:{} status_code:{} reason:{} errorText:{} url:{}".format(
            domains, response.status_code, response.reason, response._content, digicert_url)
        log.error(msg)
        raise Exception(msg)

    order_response = response.json()
    log.debug(order_response)

    log.info("Successfully called DigiCert API retCode:{} url:{} reply:{}".format(
        response.status_code, digicert_url, order_response))

    return order_request, order_response


def search_orders(domains, common_name_only=True, test=False):
    test = 'test' if test else 'live'
    digicert_account = __salt__['secrets.get'](
        'vendors/digicert/{test}'.format(test=test))
    if isinstance(domains, (str, unicode)):
        domains = domains.split(',')
    log.debug("Domains: " + str(domains))

    url = "https://www.digicert.com/services/v2/order/certificate"

    headers = digicert_account['headers']
    params = {
        "filters[common_name]": domains[0],
        "sort": "-date_created",
    }
    response = requests.request("GET", url, headers=headers, params=params)
    response_dict = response.json()
    orders = response_dict.get("orders", [])

    for order in orders:
        if order["certificate"]["dns_names"] != domains and not common_name_only:
            continue
        if order["status"] not in ["pending","issued","waiting_pickup","reissue_pending",]:
            continue
        valid_till_dt = datetime.strptime(order["certificate"]["valid_till"], "%Y-%m-%d")
        valid_days = valid_till_dt - datetime.today()
        if valid_days.days < 61:
            continue
        return order["id"]
    return None


def download_by_order_id(order_id, test=False):
    test = 'test' if test else 'live'
    digicert_account = __salt__['secrets.get'](
        'vendors/digicert/{test}'.format(test=test))
    
    url = "https://www.digicert.com/services/v2/certificate/download/order/{order_id}/format/pem_all".format(order_id=order_id)
    headers = digicert_account['headers']
    response = requests.request("GET", url, headers=headers)

    pems = response.text
    pems = pems.replace("\r\n", "\n")
    if "BEGIN" in pems:
        return pems
    else:
        return None


def _save_data_dir(cert_name, pod_name=None, order_id=None):
    """
    Takes a KV mapping a filename to corresponding data and writes to a backup directory.
    """
    if pod_name is not None and order_id is not None:
        dir_id = '/data/vault/backup/certs/digicert/ids/{order_id}'.format(
            order_id=order_id)
        dir_pods = '/data/vault/backup/certs/digicert/pods'.format(
            pod_name=pod_name)
        if six.PY3:
            os.makedirs(dir_id, exist_ok=True)
            os.makedirs(dir_pods, exist_ok=True)
        else:
            try:
                os.makedirs(dir_id)
            except os.error:
                pass
            try:
                os.makedirs(dir_pods)
            except os.error:
                pass
        dir_pod = dir_pods + '/' + pod_name
        if os.path.islink(dir_pod):
            os.unlink(dir_pod)
        os.symlink(dir_id, dir_pod)
        return dir_id
    else:
        return '/data/vault/backup/certs/digicert/misc/{cert_name}'.format(cert_name=cert_name)


def _save_data(save_dir, **kwargs):
    """
    Takes a KV mapping a filename to corresponding data and writes to a backup directory.
    """
    if six.PY3:
        os.makedirs(save_dir, exist_ok=True)
    else:
        try:
            os.makedirs(save_dir)
        except os.error:
            pass
    for k, v in kwargs.items():
        if v is not None:
            if type(v) is bytes:
                v = v.decode('utf-8')
            fn = save_dir + '/' + k
            with open(fn, 'w') as f:
                f.write(v)


def get_cert_chain_object(cert_name, pod_name=None, domains=None, force_order=False, root_g2=None, test=False):
    """
    Function which orders a new certificate from DigiCert and returns a CertChain object. Also performs validation
    on the new certificate and its key.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    certs_utils.py CertChain object.
    """
    if root_g2 is None:
        if pod_name is None:
            root_g2 = __pillar__['vault']['enable'].get("digicert_root_g2", True)
        else:
            env = __grains__['env']
            pod_pillar_path = '/srv/pillar/{env}/pods/{pod_name}.sls'.format(env=env, pod_name=pod_name)
            with open(pod_pillar_path, 'r') as f:
                pod_pillar = yaml.load(f)[pod_name]

            root_g2_default = __pillar__['pod_defaults'].get('digicert_root_g2', 'km')
            root_g2 = pod_pillar.get('digicert_root_g2', root_g2_default)

            if root_g2 == 'km':
                install_key_manager_default = __pillar__['pod_defaults'].get('install_keymanager', True)
                if pod_pillar.get('install_keymanager', install_key_manager_default):
                    root_g2 = True
                else:
                    root_g2 = False
    assert isinstance(root_g2, bool)

    if pod_name is not None and domains is None:
        domains = _gen_domains(pod_name)
    elif domains is not None and pod_name is None:
        if isinstance(domains, str):
            domains = domains.split(',')
    else:
        raise Exception('Either pod_name or domains must be defined!')

    order_id = search_orders(domains, common_name_only=False) if not force_order else None
    log.debug("Using order_id: " + str(order_id))
    if order_id is None:
        key_pair = _gen_key_pair()
        private_key_pem = OpenSSL.crypto.dump_privatekey(
            OpenSSL.crypto.FILETYPE_PEM, key_pair)

        (order_request, order_response) = _digicert_order(domains, key_pair, root_g2=root_g2, test=test)
        order_id = order_response["id"]

        save_dir = _save_data_dir(cert_name, pod_name=pod_name, order_id=order_id)
        _save_data(save_dir, **{
            'private_key.pem': private_key_pem,
        })
        _save_data(save_dir, **{
            'order_request.json': json.dumps(order_request),
            'order_response.json': json.dumps(order_response),
        })
    else:
        save_dir = _save_data_dir(cert_name, pod_name=pod_name, order_id=order_id)
        with open(save_dir + "/private_key.pem", "r") as f:
            private_key_pem = f.read()

    cert_chain_pems = None
    for _ in range(60):
        cert_chain_pems = download_by_order_id(order_id)
        if cert_chain_pems is not None:
            break
        sleep(2)
    if cert_chain_pems is None:
        raise Exception(
            'DigiCert order response did not have any certificates.')
    log.debug("### CERT CHAIN")
    log.debug(cert_chain_pems)
    log.debug("### PRIVATE KEY")
    log.debug(private_key_pem)
    save_dir = _save_data_dir(cert_name, pod_name=pod_name, order_id=order_id)
    _save_data(save_dir, **{
        'chain.pem': cert_chain_pems,
    })

    if pod_name is not None:
        params = __salt__['certs_utils.get_cert_chain_params'](
            cert_name, pod_name=pod_name)
        params['source'] = 'DigiCert{test}/{pod_name}/{order_id}' \
            .format(test='-test' if test else '', pod_name=pod_name, order_id=order_id)
    else:
        params = {}
    cco = CertChain(**params)
    cco.load_pems(cert_chain_pems)
    cco.load_pems(private_key_pem)
    __salt__['certs_vault.upload_cert_chain_object'](
        cco, cert_name, pod_name=pod_name)
    return cco


def get_cert_chain_info(cert_name, pod_name=None, domains=None, force_order=False, root_g2=None, test=False):
    """
    User callable function which takes a pod name and returns useful cert information on a newly ordered
    DigiCert certificate. This function also performs validation.
    """
    cco = get_cert_chain_object(
        cert_name, pod_name=pod_name, domains=domains, force_order=force_order, root_g2=root_g2, test=test)
    return cco.get_certs_info() if cco else "No certificate found!"
