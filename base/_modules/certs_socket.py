# -*- coding: utf-8 -*-
"""
This file contains functions to easily inspect certificates on a socket.
"""

from __future__ import absolute_import, print_function, with_statement
import socket
from OpenSSL import SSL
from sym.certificates.cert_chain import CertChain
import logging
log = logging.getLogger(__name__)


def _get_socket_certs(hostname, port):
    dst = (hostname, port)
    ctx = SSL.Context(SSL.SSLv23_METHOD)
    s = socket.create_connection(dst)
    s = SSL.Connection(ctx, s)
    s.set_connect_state()
    s.set_tlsext_host_name(dst[0].encode('latin-1'))

    try:
        s.do_handshake()
    except SSL.Error:
        try:
            s.sendall(b'HEAD / HTTP/1.0\n\n')
        except SSL.Error:
            pass
        try:
            s.recv(16)
        except SSL.ZeroReturnError:
            pass

    cert_chain = s.get_peer_cert_chain()
    try:
        s.shutdown()
    except SSL.Error:
        pass

    return cert_chain


def get_cert_chain_object(hostname, port):
    certs = _get_socket_certs(hostname, port)
    params = {}
    params['source'] = 'socket {hostname}:{port}'.format(
        hostname=hostname, port=port)
    cco = CertChain(**params)
    cco.load(certs)
    return cco


def get_cert_chain_info(hostname, port):
    cco = get_cert_chain_object(hostname, port)
    return cco.get_certs_info() if cco else "No certificate found!"


def get_cert_chain_summary(hostname, port):
    cco = get_cert_chain_object(hostname, port)
    return cco.get_certs_summary()


def compare_socket_to_vault(hostname, port, cert_name, pod_name=None):
    vault_cco = __salt__['certs_vault.get_cert_chain_info'](
        cert_name, pod_name=pod_name)
    socket_cco = get_cert_chain_info(hostname, port)
    return socket_cco.compare(vault_cco)
