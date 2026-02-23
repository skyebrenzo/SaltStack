# -*- coding: utf-8 -*-
"""
This file contains modules that simplify JKS ops.
"""

from __future__ import absolute_import, print_function, with_statement
import base64
from datetime import datetime
import jks
import os
import shutil
import OpenSSL
from sym.certificates.cert_chain import CertChain, Cert
import logging
log = logging.getLogger(__name__)


def cert_chain_object_to_jks_object(jks_name, cert_chain_object):
    """
    Creates a JKS keystore from an instance of certs_utils.py CertChain object.
    """
    asn1_chain = [cert_object.get_asn1()
                  for cert_object in cert_chain_object.get_cert_chain()]
    asn1_key = cert_chain_object.get_certificate().get_private_key().get_asn1()
    pke = jks.PrivateKeyEntry.new(
        jks_name,
        asn1_chain,
        asn1_key,
        'rsa_raw'
    )
    return jks.KeyStore.new('jks', [pke])


def jks_object_to_jks_bin(jks_object, passphrase='', encode_base64=False):
    passphrase = str(passphrase) if passphrase is not None else ''
    jks_bin = jks_object.saves(passphrase)
    if encode_base64:
        return base64.b64encode(jks_bin).decode('utf-8')
    else:
        return jks_bin


def cert_chain_object_to_jks_bin(jks_name, cert_chain_object, passphrase='', encode_base64=False):
    jks_object = cert_chain_object_to_jks_object(jks_name, cert_chain_object)
    return jks_object_to_jks_bin(jks_object, passphrase=passphrase, encode_base64=encode_base64)


_ASN1 = OpenSSL.crypto.FILETYPE_ASN1


def jks_path_to_named_cert_chain_object(jks_path, passphrase=''):
    passphrase = str(passphrase) if passphrase is not None else ''
    keystore = jks.KeyStore.load(jks_path, passphrase)
    return jks_object_to_named_cert_chain_object(keystore)


def jks_object_to_named_cert_chain_object(jks_object):
    ret = {}
    for jks_name, pk_entry in jks_object.private_keys.items():
        # if the key could not be decrypted using the store password, decrypt with a custom password now
        # if not pk_entry.is_decrypted():
        #   pk_entry.decrypt(key_password)
        cco = CertChain()
        ret[jks_name] = cco
        for cert in pk_entry.cert_chain:
            cert = OpenSSL.crypto.load_certificate(_ASN1, cert[1])
            cco.load_pems(OpenSSL.crypto.dump_certificate(
                OpenSSL.crypto.FILETYPE_PEM, cert))
        for alias, cert in jks_object.certs.items():
            c = OpenSSL.crypto.load_certificate(_ASN1, cert.cert)
            try:
                cco.load_pems(OpenSSL.crypto.dump_certificate(
                    OpenSSL.crypto.FILETYPE_PEM, c))
            except Exception as e:
                if str(e) != "Already have a public certificate!":
                    raise e
        if pk_entry.pkey:
            pkey = OpenSSL.crypto.load_privatekey(_ASN1, pk_entry.pkey)
            cco.load_pems(OpenSSL.crypto.dump_privatekey(
                OpenSSL.crypto.FILETYPE_PEM, pkey))
    return ret


def named_cert_chain_object_to_md5(named_cco):
    log.debug(named_cco)
    return '\n'.join([name+'\n'+cco.md5() for name, cco in sorted(list(named_cco.items()))])


def jks_object_md5(jks_object):
    named_cco = jks_object_to_named_cert_chain_object(jks_object)
    return named_cert_chain_object_to_md5(named_cco)


def jks_path_md5(jks_path, passphrase=''):
    try:
        named_cco = jks_path_to_named_cert_chain_object(
            jks_path, passphrase=passphrase)
        return named_cert_chain_object_to_md5(named_cco)
    except jks.KeystoreSignatureException:
        return None


def write_pem_files_to_jks_path(output_path, jks_name, passphrase='', *filenames):
    cco = __salt__[
        'certs_utils.load_pem_files_to_cert_chain_object'](*filenames)
    jks_bin = cert_chain_object_to_jks_bin(
        jks_name, cco, passphrase=passphrase, encode_base64=False)
    with open(output_path, 'wb') as f:
        f.write(jks_bin)


def write_vault_cert_to_jks_path(cert_name, pod_name, output_path, passphrase=''):
    cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    jks_bin = cert_chain_object_to_jks_bin(
        pod_name, cco, passphrase=passphrase, encode_base64=False)
    with open(output_path, 'wb') as f:
        f.write(jks_bin)


def jks_path_to_named_cert_chain_info(jks_path, passphrase=''):
    return {
        cco_name: cco.get_certs_info()
        for cco_name, cco
        in jks_path_to_named_cert_chain_object(jks_path, passphrase=passphrase).items()
    }


def jks_path_to_named_cert_chain_summary(jks_path, passphrase=''):
    return {
        cco_name: cco.get_certs_summary()
        for cco_name, cco
        in jks_path_to_named_cert_chain_object(jks_path, passphrase=passphrase).items()
    }


def upload_jks_path_to_vault(cert_name, jks_path, jks_alias_name, pod_name=None, passphrase=''):
    cco = jks_path_to_named_cert_chain_object(jks_path, passphrase)
    cco = cco[jks_alias_name]
    __salt__['certs_vault.upload_cert_chain_object'](
        cco, cert_name, pod_name=pod_name)
    return __salt__['certs_vault.get_cert_chain_info'](cert_name, pod_name=pod_name)


def manage_trusted_cert_entries(name, cert_name, jks_path, jks_alias_name, pod_name=None, passphrase='', CN=None):
    test = __opts__.get('test', False)
    new_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    if new_cco is None:
        return {
            'name': name,
            'changes': {},
            'result': False,
            'comment': 'Failed to get certificate from Vault',
        }
    new_co_list = new_cco.get_ca_certificates()
    new_co_list.reverse()
    new_co_list.append(new_cco.get_certificate())
    try:
        new_co = next(co for co in new_co_list if co.get_subject()["CN"] == CN or CN is None)
    except StopIteration:
        return {
            'name': name,
            'changes': {},
            'result': False,
            'comment': 'Failed to find CN {} in vault cert chain'.format(CN),
        }

    if os.path.isfile(jks_path):
        try:
            jks_keystore_old = jks.KeyStore.load(jks_path, passphrase)
        except jks.util.KeystoreSignatureException as e:
            return {
                'name': name,
                'changes': {},
                'result': False,
                'comment': e.message,
            }
        old_trustedcertentity = jks_keystore_old.certs.get(jks_alias_name, None)
    else:
        jks_keystore_old = None
        old_trustedcertentity = None

    old_co = None
    if old_trustedcertentity is not None:
        # compare the certificate in the jks with the one in the vault
        old_der = OpenSSL.crypto.load_certificate(_ASN1, old_trustedcertentity.cert)
        old_pem = OpenSSL.crypto.dump_certificate(
            OpenSSL.crypto.FILETYPE_PEM, old_der)
        old_co = Cert(old_pem)

        if old_co.get_summary() == new_co.get_summary():
            return {
                'name': name,
                'changes': {},
                'result': True,
                'comment': 'Certificate {} already exists and up to date in jks'.format(cert_name),
            }

    old_jks_entries = jks_keystore_old.entries.values() if jks_keystore_old else []
    old_jks_entries = [cert_entry for cert_entry in old_jks_entries if cert_entry.alias != jks_alias_name]
    new_der = OpenSSL.crypto.dump_certificate(OpenSSL.crypto.FILETYPE_ASN1, new_co.get_x509())
    new_trustedcertentry = jks.TrustedCertEntry.new(jks_alias_name, new_der)
    old_jks_entries.append(new_trustedcertentry)
    jks_keystore_new = jks.KeyStore.new('jks', old_jks_entries)
    if not test:
        if os.path.exists(jks_path):
            timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
            jks_path_backup = jks_path + '.' + timestamp
            shutil.copy2(jks_path, jks_path_backup)
        jks_keystore_new.save(jks_path, passphrase)
        return {
            'name': name,
            'changes': {
                'old': old_co.get_summary() if old_co else None,
                'new': new_co.get_summary(),
            },
            'result': True,
            'comment': 'Keystore updated!',
        }
    else:
        return {
            'name': name,
            'changes': {
                'old': old_co.get_summary() if old_co else None,
                'new': new_co.get_summary(),
            },
            'result': None,
            'comment': 'Test mode, keystore would have been updated!',
        }
