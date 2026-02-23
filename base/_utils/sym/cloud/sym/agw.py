# -*- coding: utf-8 -*-
"""
This file contains Salt modules for interacting with pod load balancers.
"""

from __future__ import absolute_import, print_function, with_statement

import logging
import re

from sym.cloud.sym.certificates import SocketCertificate
from sym.network.simple_dns import get_cnames

log = logging.getLogger(__name__)


class AGW:
    CNAME_RE = re.compile(
        r"agw-(?P<name>[a-z][a-z0-9]+)-(?P<region>[a-z][a-z0-9]+)-(?P<env>[a-z]+)\.(?P<env2>[a-z]+)\.symphony\.com\.?"
    )

    @staticmethod
    def from_domain_name(vanity_name, scheme="external"):
        agws = []
        for agw_name in get_cnames(vanity_name, scheme):
            for cname in get_cnames(agw_name, scheme):
                agws.append(AGW(vanity_name, agw_name, cname, scheme))
        agws = [agw for agw in agws if agw.is_valid()]
        return agws

    def __init__(self, vanity_name, agw_name, cname, scheme):
        self._vanity_name = vanity_name
        self._agw_name = agw_name
        self._cname = cname
        match = AGW.CNAME_RE.match(agw_name)
        if match is None:
            self._valid = False
        else:
            self._valid = True
            # self._name = match.group("name")
            self._region = match.group("region")
            self._env = match.group("env")
            self._scheme = scheme

    def is_valid(self):
        return self._valid

    def get_hostname(self):
        return self._agw_name

    def get_cname(self):
        return self._cname

    def get_server_name(self):
        return self._vanity_name

    def get_listeners_https(
        self,
        ports=[
            443,
        ],
    ):
        return [
            listener
            for listener in self.get_listeners(ports=ports)
            if listener.get_protocol().lower() == "https"
        ]

    def get_certs_summary(self):
        return {
            listener.get_port(): {
                cert.get_id(): cert.get_certs_summary()
                for cert in listener.get_certificates()
            }
            for listener in self.get_listeners_https()
        }

    def get_name(self):
        return self._agw_name

    def get_listeners(self, ports=None):
        for listener in [AGWListener(self)]:
            if ports is not None and listener.get_port() not in ports:
                continue
            yield listener


class AGWListener:
    def __init__(self, agw):
        self._agw = agw

    def get_protocol(self):
        return "https"

    def get_port(self):
        return 443

    def get_certificates(self):
        return [
            SocketCertificate(
                self._agw.get_cname(),
                self.get_port(),
                server_name=self._agw.get_server_name(),
            )
        ]

    def set_certificate(self, aws_certificate):
        raise Exception("Cannot set AGW certificate via Salt!")
