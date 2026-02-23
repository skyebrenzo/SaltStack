# -*- coding: utf-8 -*-
"""
This file contains Salt modules for interacting with pod load balancers.
"""

from __future__ import absolute_import, print_function, with_statement

import logging

log = logging.getLogger(__name__)

import re
from datetime import datetime
from time import sleep

from sym.cloud.aws.certificates import AWSCertificate
from sym.network.simple_dns import get_cnames


def _stringify(data):
    for k, v in data.items():
        if type(v) is datetime:
            data[k] = v.isoformat()


_ELB_CNAME_RE = re.compile(
    "(?P<internal>internal-)?(?P<name>[a-z][a-z0-9-]+?)-(?P<id>\d+)\.(?P<region>[a-z0-9-]+)\.elb\.amazonaws.com\.?"
)


def _elb_cname_to_elb_dns_info(cname):
    match = _ELB_CNAME_RE.match(cname)
    if match is None:
        raise Exception("Check the ELB cname: " + cname)
    return {
        "cname": cname.rstrip("."),
        "name": match.group("name"),
        "region": match.group("region"),
        "id": match.group("id"),
        "scheme": "internal" if match.group("internal") else "internet-facing",
    }


class ELB:
    @staticmethod
    def from_domain_name(session, domain_name, scheme="external"):
        cnames = get_cnames(domain_name, scheme)
        # TODO raise exception if ELB cannot be found.
        return [
            ELB.from_cname(session, cname)
            for cname in cnames
            if cname.rstrip(".").endswith("elb.amazonaws.com")
        ]

    @staticmethod
    def from_cname(session, cname):
        info = _elb_cname_to_elb_dns_info(cname)
        try:
            return ELBv1(session, info["name"], info["cname"])
        except:
            return ELBv2(session, info["name"], info["cname"])

    def __new__(cls, *args, **kwargs):
        if cls is ELB:
            raise TypeError("base class may not be instantiated")
        return object.__new__(cls)

    def get_listeners_https(
        self,
        ports=[
            443,
        ],
    ):
        return [
            l
            for l in self.get_listeners(ports=ports)
            if l.get_protocol().lower() == "https"
        ]

    def get_certs_summary(self):
        return {
            listener.get_port(): {
                cert.get_arn(): cert.get_certs_summary()
                for cert in listener.get_certificates()
            }
            for listener in self.get_listeners_https()
        }


class ELBv1(ELB):
    def __init__(self, session, load_balancer_name, load_balancer_cname):
        self._session = session
        self._client = self._session.get_elb_client()
        data = self._client.describe_load_balancers(
            LoadBalancerNames=[load_balancer_name]
        )
        try:
            self._data = next(description for description in data["LoadBalancerDescriptions"] if description["DNSName"].rstrip(".")==load_balancer_cname)
        except StopIteration:
            raise Exception("Could not find load balancer {}!".format(load_balancer_cname))

    def get_arn(self):
        # https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/load-balancer-authentication-access-control.html
        # network: arn:aws:elasticloadbalancing:region-code:account-id:loadbalancer/net/load-balancer-name/load-balancer-id
        # classic: arn:aws:elasticloadbalancing:region-code:account-id:loadbalancer/load-balancer-name
        return (
            "arn:aws:elasticloadbalancing:"
            + self._session.get_region()
            + ":"
            + str(self._session.get_account_id())
            + ":loadbalancer/"
            + self.get_name()
        )

    def get_data(self):
        return self._data

    def get_id(self):
        return 0  # self._data['LoadBalancerId']

    def get_name(self):
        return self._data["LoadBalancerName"]

    def get_listeners(self, ports=None):
        for listener_data in self._data["ListenerDescriptions"]:
            listener = ELBv1Listener(self._session, listener_data, self)
            if ports is not None and listener.get_port() not in ports:
                continue
            yield listener


class ELBv1Listener:
    def __init__(self, session, data, elb):
        self._elb = elb
        self._session = session
        self._data = data["Listener"]

    def get_id(self):
        return "0"

    # def get_arn(self):
    # arn:aws:elasticloadbalancing:region-code:account-id:listener/load-balancer-name/load-balancer-id/listener-id
    # return 'arn:aws:elasticloadbalancing:'+self._session.get_region()+':'+self._session.get_account_id()+':listener/'+self._elb.get_name()+'/'+self._elb.get_id()+'/'+self.get_id()

    def get_data(self):
        return self._data

    def get_protocol(self):
        return self._data["Protocol"]

    def get_port(self):
        return self._data["LoadBalancerPort"]

    def get_certificates(self):
        if "SSLCertificateId" not in self._data:
            return []
        return [AWSCertificate.from_arn(self._session, self._data["SSLCertificateId"])]

    def set_certificate(self, aws_certificate):
        client = self._session.get_elb_client()
        for i in range(10):
            try:
                response = client.set_load_balancer_listener_ssl_certificate(
                    LoadBalancerName=self._elb.get_name(),
                    LoadBalancerPort=self.get_port(),
                    SSLCertificateId=aws_certificate.get_arn(),
                )
                break
            except client.exceptions.CertificateNotFoundException:
                # exception occurs when copying cert to various regions
                sleep(3)


class ELBv2(ELB):
    def __init__(self, session, load_balancer_name, load_balancer_cname):
        self._session = session
        self._client = self._session.get_elbv2_client()
        self._client.describe_load_balancers()
        data = self._client.describe_load_balancers(Names=[load_balancer_name])
        try:
            self._data = next(description for description in data["LoadBalancers"] if description["DNSName"].rstrip(".")==load_balancer_cname)
        except StopIteration:
            raise Exception("Could not find load balancer {}!".format(load_balancer_cname))



    def get_arn(self):
        # arn:aws:elasticloadbalancing:region-code:account-id:loadbalancer/app/load-balancer-name/load-balancer-id
        return self._data["LoadBalancerArn"]

    def get_data(self):
        return self._data

    def get_listeners(self, ports=None):
        marker = ""
        while True:
            if marker:
                resp = self._client.describe_listeners(
                    LoadBalancerArn=self.get_arn(), PageSize=400, Marker=marker
                )
            else:
                resp = self._client.describe_listeners(
                    LoadBalancerArn=self.get_arn(), PageSize=400
                )
            for data in resp["Listeners"]:
                listener = ELBv2Listener(self._session, data)
                if ports is not None and listener.get_port() not in ports:
                    continue
                yield listener
            marker = resp.get("NextMarker", "")
            if not marker:
                break


class ELBv2Listener:
    def __init__(self, session, data):
        self._session = session
        self._client = self._session.get_elbv2_client()
        self._data = data

    def get_arn(self):
        return self._data["ListenerArn"]

    def get_data(self):
        return self._data

    def get_protocol(self):
        return self._data["Protocol"]

    def get_port(self):
        return self._data["Port"]

    def get_certificates(self):
        # this also appears in describe_listener_certificates
        arns = [
            cert_arn["CertificateArn"]
            for cert_arn in self._data.get("Certificates", [])
        ]

        marker = ""
        while True:
            if marker:
                resp = self._client.describe_listener_certificates(
                    ListenerArn=self.get_arn(), PageSize=400, Marker=marker
                )
            else:
                resp = self._client.describe_listener_certificates(
                    ListenerArn=self.get_arn(), PageSize=400
                )
            arns += [
                listcert["CertificateArn"] for listcert in resp.get("Certificates", [])
            ]
            marker = resp.get("NextMarker", "")
            if not marker:
                break
        for arn in set(arns):
            yield AWSCertificate.from_arn(self._session, arn)

    def set_certificate(self, aws_certificate, remove_old_certs=True):
        if remove_old_certs:
            old_aws_certificates = self.get_certificates()
        # Add the new certificate
        self._client.add_listener_certificates(
            ListenerArn=self.get_arn(),
            Certificates=[{"CertificateArn": aws_certificate.get_arn()}],
        )
        # Set the new certificate as default
        self._client.modify_listener(
            ListenerArn=self.get_arn(),
            Certificates=[{"CertificateArn": aws_certificate.get_arn()}],
        )
        if remove_old_certs:
            for aws_certificate in old_aws_certificates:
                self.remove_certificate(aws_certificate)

    def remove_certificate(self, aws_certificate):
        self._client.remove_listener_certificates(
            ListenerArn=self.get_arn(),
            Certificates=[{"CertificateArn": aws_certificate.get_arn()}],
        )
