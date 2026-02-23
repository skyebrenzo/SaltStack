# -*- coding: utf-8 -*-
"""
This file contains several high level certificate classes wrapping OpenSSL, as well as several certificate
utilities which help to load and extract metadata.
"""

from __future__ import absolute_import, print_function, with_statement
import sys
from pprint import pprint
from OpenSSL import crypto
from sym.certificates.cert_chain_utils import *
from sym.certificates.cert_chain import CertChain, Cert
import logging
log = logging.getLogger(__name__)


def pem_to_x509(pem):
    """
    Converts a certificate PEM string to X509 object.
    """
    return crypto.load_certificate(crypto.FILETYPE_PEM, pem)


def pem_to_private_key(pem):
    """
    Converts a certificate PEM string to PKey object.
    """
    return crypto.load_privatekey(crypto.FILETYPE_PEM, pem)


def pem_list_to_x509_list(pem_list):
    """
    Converts a list of PEMs to a list of X509 objects.
    """
    return [pem_to_x509(pem) for pem in pem_list]


def load_pem_file_to_cert_list(filename):
    """
    Converts a text file which may contain several PEM strings into a list of PEM strings.
    """
    return [Cert(pem) for pem in load_pem_file_to_pem_list(filename)]


def load_pem_file_to_cert_info_list(filename):
    """
    Converts PEMs from a file into list of metadata.
    """
    return [cert.get_info() for cert in load_pem_file_to_cert_list(filename)]


def load_pem_files_to_cert_chain_object(*filenames, **params):
    """
    Converts PEMs from several files into a CertChain object.
    """
    cc = CertChain(**params)
    for filename in filenames:
        if filename is None:
            continue
        pem_list = load_pem_file_to_pem_list(filename)
        for pem in pem_list:
            cc.load_pem(pem)
    return cc


def load_pem_files_to_cert_chain_info(*filenames, **params):
    """
    Converts PEMs from several files into metadata computed by CertChain class.
    """
    cc = load_pem_files_to_cert_chain_object(*filenames, **params)
    return cc.get_certs_info()


def load_pem_files_to_cert_chain_summary(*filenames, **params):
    """
    Converts PEMs from several files into metadata computed by CertChain class.
    """
    cc = load_pem_files_to_cert_chain_object(*filenames, **params)
    return cc.get_certs_summary()


def load_pem_files_to_cert_chain_pem_list(*filenames, **params):
    cc = load_pem_files_to_cert_chain_object(*filenames, **params)
    return cc.get_cert_chain_pem()


def main():
    func = sys.argv[1]
    args = sys.argv[2:]
    if func == 'load_pem_files_to_cert_chain_info':
        pprint(load_pem_files_to_cert_chain_info(*args))
    elif func == 'load_pem_files_to_cert_chain_pem_list':
        print(load_pem_files_to_cert_chain_pem_list(*args))
    elif func == 'load_pem_files_to_cert_chain_summary':
        pprint(load_pem_files_to_cert_chain_summary(*args))


if __name__ == "__main__":
    main()
