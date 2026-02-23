# -*- coding: utf-8 -*-
"""
This file contains several high level certificate classes wrapping OpenSSL, as well as several certificate
utilities which help to load and extract metadata.
"""

from __future__ import absolute_import, print_function, with_statement
from collections import defaultdict
from OpenSSL.crypto import PKey, X509
from sym.certificates.cert_chain_utils import load_pem_file_to_pem_list, pem_text_to_pem_list
from OpenSSL import crypto
from Crypto.Util import asn1
import six
import certifi
from hashlib import md5
from datetime import datetime
import hashlib
import logging
log = logging.getLogger(__name__)


try:
    from collections.abc import Mapping
except:
    from collections import Mapping


def _decode_component(blist):
    """
    Retrieves KV pairs from X509 components.
    """
    return {
        k.decode('utf-8'): v.decode('utf-8')
        for (k, v) in blist
    }


class CertChain(Mapping):
    """
    CertChain represents the certificate chain and private keys, and verifies the chain from CA to public certificate.

    CertChain will also do the following:
    1. Verifies the private key against the public certificate.
    2. Calculates whether the certificate should be deployed or not.

    Usage:
    1. Initialize this class.
    2. Use load_pems to load PEM files (each file may contain several PEM entries) in the following order:
       A. public certificate
       B. CA certs, with root cert last
       C. private key, which can be loaded any time after the public certificate is loaded
    3. Use any of the exposed methods to analyze the certificate or generate an output.
    """

    def __init__(self, **params):
        self.ca_certificates = []
        self.certificate = None
        self.private_key = []

        self.skid_certificate = {}
        self.skid_akid = {}

        self.params = params
        self.info = None

    def keys(self):
        return self.get_certs_info().keys()

    def __getitem__(self, key):
        return self.get_certs_info()[key]

    def __iter__(self):
        return iter(self.get_certs_info())

    def __len__(self):
        return len(self.get_certs_info())

    def load(self, resource):
        if type(resource) is list:
            for r in resource:
                self.load(r)
        elif type(resource) is str:
            self.load_pems(resource)
        elif six.PY2 and type(resource) is unicode:
            self.load_pems(resource)
        elif type(resource) is X509:
            self.load_cert(resource)
        elif type(resource) is PKey:
            self.load_key(resource)
        else:
            raise Exception(
                'Unrecognized resource type: {}'.format(type(resource)))

    def load_pems(self, pem_chain):
        """
        Loads multiple PEM contained in one string into this object.

        Accepts a list of individual PEMs or a string of several PEMs.
        """
        if type(pem_chain) is bytes:
            pem_chain = pem_chain.decode('utf-8')
        if type(pem_chain) is str or (six.PY2 and type(pem_chain) is unicode):
            pem_chain = pem_text_to_pem_list(pem_chain)
        for pem in pem_chain:
            self.load_pem(pem)

    def load_pem(self, pem):
        """
        Evaluates a PEM string, determines if it is a cert or a key, and loads into this object.
        """
        self.info = None
        first_line = pem.strip().splitlines()[0]
        if 'BEGIN CERTIFICATE' in first_line:
            self.load_cert(pem)
        elif 'BEGIN RSA PRIVATE KEY' in first_line or 'BEGIN PRIVATE KEY' in first_line:
            self.load_key(pem)
        else:
            raise Exception('Not a recognized PEM:\n'+first_line)

    def load_cert(self, cert):
        self.info = None
        cert = Cert(cert)
        if not cert.is_ca():
            if self.certificate:
                if self.certificate.get_subject_key_id() == cert.get_subject_key_id():
                    return
                else:
                    raise Exception('Already have a public certificate!')
            else:
                self.certificate = cert
        else:
            cert_skid = cert.get_subject_key_id()
            if cert_skid in [ca.get_subject_key_id() for ca in self.ca_certificates] or \
                    (cert_skid in self.skid_certificate and cert_skid in self.skid_akid):
                return
            self.skid_certificate[cert_skid] = cert
            self.skid_akid[cert_skid] = cert.get_authority_key_id()

        self._process_private_key()
        self._process_ca_chain()

    def load_key(self, key):
        self.info = None
        if type(key) is str or (six.PY2 and type(key) is unicode):
            self.private_key.append(Key(key, 'private'))
        elif type(key) is PKey:
            self.private_key.append(Key(key, 'private'))
        else:
            raise Exception('Unrecognized private key type.')

        self._process_private_key()

    def _process_ca_chain(self):
        if self.certificate:
            last_akid = None
            if self.ca_certificates:
                last_akid = self.ca_certificates[-1].get_authority_key_id()
            elif self.certificate:
                last_akid = self.certificate.get_authority_key_id()

            while last_akid:
                if last_akid is not None and last_akid in self.skid_certificate:
                    self.ca_certificates.append(
                        self.skid_certificate.pop(last_akid))
                last_akid = self.skid_akid.pop(last_akid, None)

    def _process_private_key(self):
        if self.certificate and self.certificate.get_private_key() is None:
            for private_key in self.private_key:
                self.certificate.add_private_key(private_key)

    def __gt__(self, other):
        """
        Compares two CertChain objects to see which one is better to deploy.
        """
        if not self.get_certificate().is_wildcard() and other.get_certificate().is_wildcard():
            return True
        if self.get_certificate().get_not_after() >= other.get_certificate().get_not_after():
            return True
        return False

    def __lt__(self, other):
        """
        Compares two CertChain objects to see which one is better to deploy.
        """
        return not self.__gt__(self, other)

    def compare(self, other_cco):
        if self.get_certificate().get_subject_key_id() != other_cco.get_certificate().get_subject_key_id():
            return False
        self_ca = self.get_ca_certificates()
        other_ca = other_cco.get_ca_certificates()
        if len(self_ca) != len(other_ca):
            return False
        ca_pairs = zip(self_ca, other_ca)
        for a, b in ca_pairs:
            if a.get_subject_key_id() != b.get_subject_key_id():
                return False
        return True

    def validate_domain(self, domain):
        return self.get_certificate().validate_domain(domain)

    def get_certificate(self):
        """
        Returns the public certificate.
        """
        return self.certificate

    def get_ca_certificates(self):
        return self.ca_certificates

    def is_deployable(self, days=0):
        """
        This certificate chain meets the minimum requirements to be deployed.
        """
        cert = self.get_certificate()
        if cert is None:
            return False
        if not self.params.get('allow_wildcards', True) and cert.is_wildcard():
            return False
        self.verify_chain()
        return cert.is_private_key_present() \
            and self.get_certificate().is_valid_days(days)
        # and cert.is_verified_chain() \

    def get_kv(self, pod_name=None, with_jks=False):
        """
        Returns cert chain and private key, along with the source of the certs.
        This KV forms the data which gets stored in Vault.
        """
        kv = {
            'ca_chain': self.get_ca_chain_pem(),
            'cert': self.get_cert_pem(),
            'key': self.get_certificate().get_private_key().export_pem(),
        }
        if 'source' in self.params:
            kv['source'] = self.params['source']

        if with_jks:
            jks_name = self.params['jks_name']
            jks_passphrase = self.params['jks_passphrase']
            kv['jks_keystore_b64'] = __salt__[
                'certs_jks.create_jks_from_cert_chain_object'](jks_name, self, jks_passphrase)

        return kv

    def get_certs_info(self):
        """
        Shows metadata of cert chain.
        """
        if self.info is None:
            self.info = {
                'conditions': {
                    'deployable': self.is_deployable(),
                    'deployable_60': self.is_deployable(60),
                    'san': self.get_certificate().get_san(),
                },
                'certificate_public': self.get_certificate().get_info(),
                'certificates_ca': [c.get_info() for c in self.get_ca_certificates()],
                'certificates_unchained': [c.get_info() for c in self.skid_certificate.values()]
            }
        if 'source' in self.params:
            self.info['params'] = self.params['source']
        return self.info

    def get_certs_summary(self):
        """
        Shows summary of cert chain.
        """
        info = {
            'certificate_public': self.get_certificate().get_summary(),
            'deployable': self.is_deployable(),
        }
        return info

    def get_cert_pem(self):
        """
        Returns the public certificate PEM.
        """
        if self.certificate:
            return self.get_certificate().export_cert_pem()
        else:
            return None

    def get_ca_chain_pem(self):
        """
        Returns the CA chain PEM.
        """
        return ''.join([c.export_cert_pem() for c in self.get_ca_certificates()])

    def get_cert_chain(self):
        """
        Returns a list of CA chain and public certificate objects of class Cert.
        """
        return [self.get_certificate()] + self.get_ca_certificates()

    def get_cert_chain_pem(self):
        """
        Returns a list CA chain and public certificate PEMs.
        """
        return '\n'.join([c.export_cert_pem().strip() for c in self.get_cert_chain()])

    def get_private_key_pem(self):
        return self.get_certificate().get_private_key().export_pem()

    def md5(self):
        return hashlib.md5(six.b(self.get_cert_chain_pem())).hexdigest()

    def verify_chain(self):
        """
        Loads each cert into an OpenSSL X509Store and verifies the cert against upstream certs.
        """
        store = crypto.X509Store()

        certs = reversed([self.get_certificate()] + self.get_ca_certificates())
        for cert in certs:
            try:
                store_ctx = crypto.X509StoreContext(store, cert.get_x509())
                store_ctx.verify_certificate()
                store.add_cert(cert.get_x509())
                cert.verified_chain = True
            except crypto.X509StoreContextError as e:
                cert.verified_chain = False
                cert.append_status('ERROR VERIFYING CA CHAIN: ' + str(e))


class Key(object):
    """
    Key is a high level representation of a private or public encryption key. It contains several convenience
    functions to retrieve metadata or export a key.
    """
    pkey_type_to_name = {
        crypto.TYPE_RSA: 'rsa',
        crypto.TYPE_DSA: 'dsa',
    }

    def __init__(self, pkey_or_pem, public_private=None):
        self.type = public_private
        if type(pkey_or_pem) is crypto.PKey:
            self.key = pkey_or_pem
        else:
            if self.type == 'public':
                self.key = crypto.load_publickey(
                    crypto.FILETYPE_PEM, pkey_or_pem)
            elif self.type == 'private':
                self.key = crypto.load_privatekey(
                    crypto.FILETYPE_PEM, pkey_or_pem)

        self.modulus = None

    def export_pem(self):
        if self.type == 'public':
            return crypto.dump_publickey(crypto.FILETYPE_PEM, self.key).decode('utf-8')
        elif self.type == 'private':
            return crypto.dump_privatekey(crypto.FILETYPE_PEM, self.key).decode('utf-8')

    def get_info(self):
        key_type = self.key.type()
        info = {
            'bits': self.key.bits(),
            'type': self.pkey_type_to_name.get(self.key.type(), key_type),
            'modulus_md5': self.get_modulus_md5(),
        }
        if self.type == 'private':
            info['consistency'] = self.key.check()
        return info

    def get_pkey(self):
        return self.key

    def get_asn1(self):
        return crypto.dump_privatekey(crypto.FILETYPE_ASN1, self.get_pkey())

    def get_der(self):
        der = asn1.DerSequence()
        der.decode(self.get_asn1())
        return der

    def get_modulus(self):
        if self.modulus is None:
            self.modulus = self.get_der()[1]
        return self.modulus

    def get_modulus_md5(self):
        m = self.get_modulus()
        if m is None:
            return None
        if six.PY3:
            m = m.to_bytes(2048, byteorder='big').lstrip(b'\x00')
        else:
            h = '%x' % m
            m = ('0'*(len(h) % 2) + h).zfill(2048*2).decode('hex')
        return md5(m).hexdigest()


class Cert(object):
    """
    Cert is a high level representation of a public or CA certificate. It contains several convenience functions
    to retrieve metadata or export a certificate. It also verifies certificates against recognized root
    certificates, and against an ingested private key.
    """

    def __init__(self, cert):
        """
        Input: takes a PEM (str) or an X509 object.
        """
        if type(cert) is str or (six.PY2 and type(cert) is unicode):
            self.x509 = crypto.load_certificate(crypto.FILETYPE_PEM, cert)
        elif type(cert) is X509:
            self.x509 = cert
        else:
            raise Exception(
                'Certificate type is not recognized: ' + str(type(cert)))

        extensions = [
            self.x509.get_extension(i)
            for i in range(self.x509.get_extension_count())
        ]
        self.extensions = {}
        for extension in extensions:
            short_name = extension.get_short_name().decode('utf-8')
            try:
                self.extensions[short_name] = extension.__str__()
            except crypto.Error:
                self.extensions[short_name] = extension.get_data()
        self.subject = None
        self.issuer = None
        self.subject_key_id = None
        self.authority_key_id = None
        self.verified_chain = None

        self.private_key = None
        self.public_key = Key(self.x509.get_pubkey(), 'public')

        self.status = ''

    def _validate_domain(self, domain, wildcard):
        domain = list(reversed(domain.strip().strip('.').split('.')))
        wildcard = list(reversed(wildcard.strip().strip('.').split('.')))
        log.debug(str(domain) + '***' + str(wildcard))
        while domain and wildcard and domain[0] == wildcard[0]:
            domain.pop(0)
            wildcard.pop(0)
        return (not domain and not wildcard) or (wildcard and wildcard[0] == '*')

    def validate_domain(self, domain):
        sans = self.get_san().get('DNS', [])
        subject_cn = self.get_subject().get('CN', None)
        if subject_cn:
            sans.append(subject_cn)
        log.debug(str(sans))
        for san in sans:
            if self._validate_domain(domain, san):
                return True
        return False

    def append_status(self, status):
        self.status += ('\n\n' if self.status else '') + status

    def get_status(self):
        return self.status

    def add_private_key(self, private_key):
        if self.get_public_key().get_modulus() == private_key.get_modulus():
            self.private_key = private_key

    def get_x509(self):
        return self.x509

    def get_asn1(self):
        return crypto.dump_certificate(crypto.FILETYPE_ASN1, self.get_x509())

    def export_cert_pem(self):
        return crypto.dump_certificate(crypto.FILETYPE_PEM, self.x509).decode('utf-8')

    def get_not_before(self):
        return datetime.strptime(self.x509.get_notBefore().decode('ascii'), '%Y%m%d%H%M%SZ')

    def get_not_after(self):
        return datetime.strptime(self.x509.get_notAfter().decode('ascii'), '%Y%m%d%H%M%SZ')

    def get_private_key(self):
        return self.private_key

    def get_public_key(self):
        return self.public_key

    def get_subject(self):
        if self.subject is None:
            self.subject = _decode_component(
                self.x509.get_subject().get_components())
        return self.subject

    def get_issuer(self):
        if self.issuer is None:
            self.issuer = _decode_component(
                self.x509.get_issuer().get_components())
        return self.issuer

    def get_subject_key_id(self):
        if self.subject_key_id is None:
            self.subject_key_id = self.extensions.get(
                'subjectKeyIdentifier', None)
        return self.subject_key_id.strip() if self.subject_key_id else None

    def get_authority_key_id(self):
        if self.authority_key_id is None:
            self.authority_key_id = self.extensions.get(
                'authorityKeyIdentifier', None)
            if self.authority_key_id:
                self.authority_key_id = self.authority_key_id.split('\n')[
                    0].strip()
                if self.authority_key_id.startswith('keyid:'):
                    self.authority_key_id = self.authority_key_id[6:]
        return self.authority_key_id.strip() if self.authority_key_id else None

    def get_san(self):
        sans = self.extensions.get('subjectAltName', '').strip()
        if not sans:
            return []
        sans_list = [san.strip().split(':') for san in sans.split(',')]
        sans_dict = defaultdict(list)
        for san_type, san_domain in sans_list:
            sans_dict[san_type].append(san_domain)
        return sans_dict

    def get_info(self):
        return {
            'subject': self.get_subject(),
            'issuer': self.get_issuer(),
            'key_id_subject': self.get_subject_key_id(),
            'key_id_authority': self.get_authority_key_id(),
            'notBefore': self.get_not_before().isoformat(),
            'notAfter': self.get_not_after().isoformat(),
            'fingerprint': self.x509.digest('sha1').decode('utf-8'),
            'serialNumber': self.x509.get_serial_number(),
            'signatureAlgorithm': self.x509.get_signature_algorithm().decode('utf-8'),
            'version': self.x509.get_version(),
            'extensions': self.extensions,
            'public_key': self.get_public_key().get_info(),
            'is_valid_certifi': self.verify_certifi(),
            'is_wildcard': self.is_wildcard(),
            'is_valid_days_0': self.is_valid_days(0),
            'is_valid_days_30': self.is_valid_days(30),
            'is_valid_days_60': self.is_valid_days(60),
            'is_ca': self.is_ca(),
            'is_private_key_present': self.is_private_key_present(),
            'private_key': self.get_private_key().get_info() if self.get_private_key() else None,
            'should_replace': self.should_replace(),
            'is_verified_chain': self.is_verified_chain(),
            'status': self.get_status(),
        }

    def get_summary(self):
        return {
            'subject': self.get_subject(),
            'issuer': self.get_issuer(),
            'key_id_subject': self.get_subject_key_id(),
            'key_id_authority': self.get_authority_key_id(),
            'public_key': self.get_public_key().get_info(),
            'notBefore': self.get_not_before().isoformat(),
            'notAfter': self.get_not_after().isoformat(),
            'fingerprint': self.x509.digest('sha1').decode('utf-8'),
            'is_verified_chain': self.is_verified_chain(),
            'subjectAltName': self.get_san(),
        }

    def is_ca(self):
        return 'CA:TRUE' in self.extensions.get('basicConstraints', '')

    def is_wildcard(self):
        return '*' in self.get_subject().get('CN', '') or \
            '*' in self.get_san()

    def is_verified_chain(self):
        """
        self.verified_chain is set by CertChain class. verified_chain evaluates to true if all the upstream certs aare signed by its immediate upstream cert.
        """
        return self.verified_chain is True

    def is_private_key_present(self):
        return True if self.get_private_key() is not None else False

    def x509_verify(self, store, x509):
        """
        Evaluates this cert against an X509 Store.
        """
        try:
            store_ctx = crypto.X509StoreContext(store, x509)
            store_ctx.verify_certificate()
            return True
        except crypto.X509StoreContextError:
            return False

    def verify_certifi(self):
        """
        Evaluates whether this cert validates against Certifi's root certs. Only CA certs will pass this test.
        """
        store = crypto.X509Store()
        pem_list = load_pem_file_to_pem_list(certifi.where())
        for pem in pem_list:
            store.add_cert(crypto.load_certificate(crypto.FILETYPE_PEM, pem))
        return self.x509_verify(store, self.x509)

    def is_valid_days(self, days=0):
        """
        Evaluates whether this cert is valid against the number of days specified.
        """
        today = datetime.now()
        diff_days = (self.get_not_after() - today).days
        return diff_days > days and self.get_not_before() <= today

    def should_replace(self):
        """
        Evaluates this cert against criteria of whether this cert should be replaced.
        """
        if self.is_wildcard():
            return True
        if not self.is_valid_days(45):
            return True
        return False
