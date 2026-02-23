from __future__ import absolute_import, print_function, with_statement

import logging
import socket

from OpenSSL import SSL
from sym.certificates.cert_chain import CertChain

log = logging.getLogger(__name__)


class SocketCertificate(CertChain):
    def __init__(self, hostname, port, server_name=None):
        self._hostname = hostname.strip().rstrip(".")
        self._port = port
        self._server_name = server_name

        CertChain.__init__(self)
        certs = self._get_socket_certs()
        self.load(certs)

    def _get_socket_certs(self):
        dst = (self._hostname, self._port)
        ctx = SSL.Context(SSL.SSLv23_METHOD)
        s = socket.create_connection(dst)
        s = SSL.Connection(ctx, s)
        s.set_connect_state()
        s.set_tlsext_host_name(self._server_name.encode("latin-1"))

        try:
            s.sendall(b"HEAD / HTTP/1.0\n\n")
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

    def get_id(self):
        if self._server_name is None:
            return self._hostname + ":" + str(self._port)
        else:
            return self._server_name + "@" + self._hostname + ":" + str(self._port)
