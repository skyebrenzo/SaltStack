# -*- coding: utf-8 -*-
"""
This file contains Salt modules for interacting with pod load balancers.
"""

from __future__ import absolute_import, print_function, with_statement

import logging

log = logging.getLogger(__name__)

from time import sleep

from sym.cloud.aws.certificates import ACMCertificate
from sym.cloud.aws.elb import ELB
from sym.cloud.aws.session import Session
from sym.cloud.sym.agw import AGW


def _get_session(pod_name):
    pod_info = __salt__["cmdb.get_pod_info"](pod_name)
    if pod_info["pod_physical_info.provider"] != "aws":
        raise Exception("Not an AWS pod!")
    aws_account = pod_info["pod_physical_info.account_name"]
    aws_region = pod_info["pod_physical_info.region"]
    return Session(aws_account, aws_region)


def _get_pod_domain_name(pod_name):
    vanity_name = __salt__["cmdb.get_pod_vanity_name"](pod_name)
    return vanity_name + ".symphony.com"


def get_elb_by_pod_name(pod_name, scheme="external"):
    session = _get_session(pod_name)

    domain_name = _get_pod_domain_name(pod_name)

    elbs = ELB.from_domain_name(
        session, domain_name, scheme=scheme
    ) + AGW.from_domain_name(domain_name, scheme=scheme)
    if len(elbs) > 1:
        raise Exception("More than 1 ELBs found.")
    elb = elbs[0] if elbs else None
    return elb


def get_elbs_by_pod_name(pod_name):
    return {
        "internal": get_elb_by_pod_name(pod_name, "internal"),
        "external": get_elb_by_pod_name(pod_name, "external"),
    }


def get_pod_elbs_certs_summary(pod_name):
    elbs = get_elbs_by_pod_name(pod_name)
    return {
        scheme: (elb.get_certs_summary() if elb is not None else None)
        for scheme, elb in elbs.items()
    }


def deploy_pod_cert(cert_name, pod_name, scheme="internal"):
    if not cert_name:
        raise Exception("Please specify a valid certificate name: {}".format(cert_name))
    session = _get_session(pod_name)
    domain_name = _get_pod_domain_name(pod_name)

    cco = __salt__["certs.get_cert_chain_object"](cert_name, pod_name=pod_name)
    if not cco.is_deployable():
        raise Exception("Certificate is not deployable!")

    acm_cco = ACMCertificate.upload_cert_chain_object(session, pod_name, cco)

    elb = get_elb_by_pod_name(pod_name, scheme)
    if not elb:
        return "The external pod endpoint is not an ELB!"
    for listener in elb.get_listeners_https():     
        listener.set_certificate(acm_cco)
        new_cco = list(listener.get_certificates())[0]
        if new_cco == acm_cco:
            return elb.get_certs_summary()     
    return "The external pod endpoint is not an ELB or an error occurred in deployment!"


def get_elb_summary(cname, aws_account="symphony-aws-dev", aws_region="us-east-1"):
    session = Session(aws_account, aws_region)

    elb = ELB.from_cname(session, cname)
    return {
        listener.get_arn(): {
            cert.get_arn(): cert.get_certs_summary()
            for cert in listener.get_certificates()
        }
        for listener in elb.get_listeners_https()
    }


def get_elb_data(cname, aws_account="symphony-aws-dev", aws_region="us-east-1"):
    session = Session(aws_account, aws_region)

    elb = ELB.from_cname(session, cname)
    return elb.get_data()
