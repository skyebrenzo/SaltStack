# -*- coding: utf-8 -*-
"""
This file contains modules that simplify Let's Encrypt ordering and downloading ops.
"""
from __future__ import absolute_import, print_function, with_statement
import logging

log = logging.getLogger(__name__)

from sym.certificates.cert_chain import CertChain
from certbot._internal import main as certbot_main

import six
import OpenSSL
import requests
import json
import os
import dns.resolver

import boto3
from certbot_dns_route53._internal.dns_route53 import Authenticator as Route53_Authenticator
from certbot_dns_cloudflare._internal.dns_cloudflare import Authenticator


def _monkey_patch_cloudflare():
    class Conf(dict):
        def conf(self, key):
            return self.get(key, None)

    def _setup_credentials(self):
        creds = __salt__["secrets.get"]("letsencrypt", service="cloudflare")
        self.credentials = Conf(creds)
        self._validate_credentials(self.credentials)

    Authenticator._setup_credentials = _setup_credentials


def _gen_domains(env, pod_name):
    """
    Generates a list of SAN domains for a given pod.
    """
    vanity_name = __salt__["cmdb.get_pod_vanity_name"](pod_name)
    env = ".{}".format(env) if env in ("dev", "qa") else ""
    if vanity_name is None:
        raise Exception("Vanity name for pod {} is not set!".format(pod_name))
    return [
        "{vanity_name}{env}.symphony.com".format(vanity_name=vanity_name, env=env),
        "{vanity_name}-api{env}.symphony.com".format(vanity_name=vanity_name, env=env),
    ]


def _get_zone_provider(domain):
    resolver = dns.resolver.Resolver()
    resolver.nameservers = ['1.1.1.1']

    domain_parts = domain.split('.')

    while len(domain_parts) > 2:
        try_domain = '.'.join(domain_parts)
        try:
            answers = resolver.query(try_domain, 'SOA')
            for rdata in answers:
                if 'cloudflare' in rdata.rname:
                    return "cloudflare"
                elif 'amazon.com' in rdata.rname:
                    return 'route53'
                else:
                    raise Exception("Could not determine DNS zone provider {}" % rdata.rname)
        except dns.resolver.NoAnswer:
            domain_parts.pop(0)
    raise Exception("Could not determine DNS zone for {}".format(domain))


def _order_cert(domains, test=True):
    """
    Orders a certificate from Let's Encrypt.
    """
    certbot_dir = "/data/vault/letsencrypt"
    certbot_options = [
        "certonly",
        "--agree-tos",
        "--email",
        "william.yap@symphony.com",
        "--config-dir",
        certbot_dir,
        "--logs-dir",
        os.path.join(certbot_dir, "log"),
        "--work-dir",
        os.path.join(certbot_dir, "work"),
        "-n",
        "--expand",
    ]
    for domain in domains:
        certbot_options.extend(("-d", domain))
    if test:
        certbot_options.append("--test-cert")
    provider = _get_zone_provider(domains[0])
    if provider == "cloudflare":
        certbot_options.append("--dns-cloudflare")
        certbot_options.append("--dns-cloudflare-propagation-seconds")
        certbot_options.append("30")
        _monkey_patch_cloudflare()

        # HACK: HOME env var has to be temporarily set in case there is
        # a ~/.cloudflare.cfg or ~/.cloudflare/cloudflare.cfg file present.
        home = os.environ.get("HOME", None)
        os.environ["HOME"] = certbot_dir
    if provider == "route53":
        certbot_options.append("--dns-route53")
        certbot_options.append("--dns-route53-propagation-seconds")
        certbot_options.append("30")
        env = __salt__["config.get"]("env")
        aws_profile_name = {
            "prod": "symphony-aws-infra",
            "uat": "symphony-aws-infra",
            "stage": "symphony-aws-infra",
            "qa": "symphony-aws-qa",
            "dev": "symphony-aws-dev",
        }[env]
        os.environ["AWS_DEFAULT_PROFILE"] = aws_profile_name
    log.debug(certbot_options)
    certbot_main.main(certbot_options)
    if provider == "cloudflare":
        if home is None:
            del os.environ["HOME"]
        else:
            os.environ["HOME"] = home

    domain = domains[0]
    if domain.startswith("*."):
        domain = domain[2:]

    with open(os.path.join(certbot_dir, "live", domain, "privkey.pem")) as f:
        private_key = f.read()
    with open(os.path.join(certbot_dir, "live", domain, "fullchain.pem")) as f:
        public_certs = f.read()
    return public_certs, private_key


def get_cert_chain_object(cert_name, pod_name=None, domains=None, test=False):
    """
    Function which orders a new certificate from Let's Encrypt and returns a CertChain object. Also performs validation
    on the new certificate and its key.

    Parameters
    ----------
    pod_name : string
      A pod_name such as 'sym-pubmy-prod-chat-glb-3'

    Returns
    -------
    certs_utils.py CertChain object.
    """
    if pod_name is not None and domains is None:
        env = __salt__["cmdb.get_pod_env"](pod_name)
        domains = _gen_domains(env, pod_name)
    elif domains is not None and pod_name is None:
        if isinstance(domains, six.string_types):
            domains = [domain.strip() for domain in domains.split(",")]
        env = __salt__["config.get"]("env")
    else:
        raise Exception("Either pod_name or domains must be defined!")

    cert_chain_pems, private_key_pem = _order_cert(domains, test)

    if pod_name is not None:
        params = __salt__["certs_utils.get_cert_chain_params"](
            cert_name, pod_name=pod_name
        )
        params["source"] = "LetsEncrypt{test}/{pod_name}".format(
            test="-test" if test else "", pod_name=pod_name
        )
    else:
        params = {}
    cert_chain_pems = cert_chain_pems.split("-\n-")[0] + "-"
    cco = CertChain(**params)
    cco.load_pems(cert_chain_pems)
    cco.load_pems("-----BEGIN CERTIFICATE-----\nMIIFFjCCAv6gAwIBAgIRAJErCErPDBinU/bWLiWnX1owDQYJKoZIhvcNAQELBQAw\nTzELMAkGA1UEBhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2Vh\ncmNoIEdyb3VwMRUwEwYDVQQDEwxJU1JHIFJvb3QgWDEwHhcNMjAwOTA0MDAwMDAw\nWhcNMjUwOTE1MTYwMDAwWjAyMQswCQYDVQQGEwJVUzEWMBQGA1UEChMNTGV0J3Mg\nRW5jcnlwdDELMAkGA1UEAxMCUjMwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEK\nAoIBAQC7AhUozPaglNMPEuyNVZLD+ILxmaZ6QoinXSaqtSu5xUyxr45r+XXIo9cP\nR5QUVTVXjJ6oojkZ9YI8QqlObvU7wy7bjcCwXPNZOOftz2nwWgsbvsCUJCWH+jdx\nsxPnHKzhm+/b5DtFUkWWqcFTzjTIUu61ru2P3mBw4qVUq7ZtDpelQDRrK9O8Zutm\nNHz6a4uPVymZ+DAXXbpyb/uBxa3Shlg9F8fnCbvxK/eG3MHacV3URuPMrSXBiLxg\nZ3Vms/EY96Jc5lP/Ooi2R6X/ExjqmAl3P51T+c8B5fWmcBcUr2Ok/5mzk53cU6cG\n/kiFHaFpriV1uxPMUgP17VGhi9sVAgMBAAGjggEIMIIBBDAOBgNVHQ8BAf8EBAMC\nAYYwHQYDVR0lBBYwFAYIKwYBBQUHAwIGCCsGAQUFBwMBMBIGA1UdEwEB/wQIMAYB\nAf8CAQAwHQYDVR0OBBYEFBQusxe3WFbLrlAJQOYfr52LFMLGMB8GA1UdIwQYMBaA\nFHm0WeZ7tuXkAXOACIjIGlj26ZtuMDIGCCsGAQUFBwEBBCYwJDAiBggrBgEFBQcw\nAoYWaHR0cDovL3gxLmkubGVuY3Iub3JnLzAnBgNVHR8EIDAeMBygGqAYhhZodHRw\nOi8veDEuYy5sZW5jci5vcmcvMCIGA1UdIAQbMBkwCAYGZ4EMAQIBMA0GCysGAQQB\ngt8TAQEBMA0GCSqGSIb3DQEBCwUAA4ICAQCFyk5HPqP3hUSFvNVneLKYY611TR6W\nPTNlclQtgaDqw+34IL9fzLdwALduO/ZelN7kIJ+m74uyA+eitRY8kc607TkC53wl\nikfmZW4/RvTZ8M6UK+5UzhK8jCdLuMGYL6KvzXGRSgi3yLgjewQtCPkIVz6D2QQz\nCkcheAmCJ8MqyJu5zlzyZMjAvnnAT45tRAxekrsu94sQ4egdRCnbWSDtY7kh+BIm\nlJNXoB1lBMEKIq4QDUOXoRgffuDghje1WrG9ML+Hbisq/yFOGwXD9RiX8F6sw6W4\navAuvDszue5L3sz85K+EC4Y/wFVDNvZo4TYXao6Z0f+lQKc0t8DQYzk1OXVu8rp2\nyJMC6alLbBfODALZvYH7n7do1AZls4I9d1P4jnkDrQoxB3UqQ9hVl3LEKQ73xF1O\nyK5GhDDX8oVfGKF5u+decIsH4YaTw7mP3GFxJSqv3+0lUFJoi5Lc5da149p90Ids\nhCExroL1+7mryIkXPeFM5TgO9r0rvZaBFOvV2z0gp35Z0+L4WPlbuEjN/lxPFin+\nHlUjr8gRsI3qfJOQFy/9rKIJR0Y/8Omwt/8oTWgy1mdeHmmjk7j1nYsvC9JSQ6Zv\nMldlTTKB3zhThV1+XWYp6rjd5JW1zbVWEkLNxE7GJThEUG3szgBVGP7pSWTUTsqX\nnLRbwHOoq7hHwg==\n-----END CERTIFICATE-----\n")
    cco.load_pems(private_key_pem)

    __salt__["certs_vault.upload_cert_chain_object"](cco, cert_name, pod_name=pod_name)
    return cco


def get_cert_chain_info(cert_name, pod_name=None, domains=None, test=False):
    """
    User callable function which takes a pod name and returns useful cert information on a newly ordered
    Let's Encrypt certificate. This function also performs validation.
    """
    cco = get_cert_chain_object(
        cert_name, pod_name=pod_name, domains=domains, test=test
    )
    return cco.get_certs_info() if cco else "No certificate found!"
