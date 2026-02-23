# -*- coding: utf-8 -*-
"""
This file contains modules that simplify JKS ops.
"""

from __future__ import absolute_import, print_function, with_statement
from sym.certificates.utils import load_pem_files_to_cert_chain_object
from sym.certificates.cert_chain import CertChain
import jks
import OpenSSL
import base64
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
    jks_bin = jks_object.saves(passphrase)
    if encode_base64:
        return base64.b64encode(jks_bin).decode('utf-8')
    else:
        return jks_bin


def cert_chain_object_to_jks_bin(jks_name, cert_chain_object, passphrase='', encode_base64=False):
    jks_object = cert_chain_object_to_jks_object(jks_name, cert_chain_object)
    return jks_object_to_jks_bin(jks_object, passphrase='', encode_base64=False)


_ASN1 = OpenSSL.crypto.FILETYPE_ASN1


def jks_path_to_named_cert_chain_object(jks_path, passphrase=''):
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
        for c in [OpenSSL.crypto.load_certificate(_ASN1, cert.cert) for alias, cert in jks_object.certs]:
            cco.load_pems(OpenSSL.crypto.dump_certificate(
                OpenSSL.crypto.FILETYPE_PEM, c))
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
    cco = load_pem_files_to_cert_chain_object(*filenames)
    jks_bin = cert_chain_object_to_jks_bin(
        jks_name, cco, passphrase=passphrase, encode_base64=False)
    with open(output_path, 'wb') as f:
        f.write(jks_bin)


def write_vault_cert_to_jks_path(cert_name, pod_name, output_path, passphrase=''):
    cco = CertChain(cert_name, pod_name=pod_name)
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
