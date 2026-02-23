from __future__ import absolute_import, print_function, with_statement
from sym.certificates.cert_chain import CertChain
import logging
log = logging.getLogger(__name__)
from time import sleep


class AWSCertificate(CertChain):
    @staticmethod
    def from_arn(session, arn):
        resource_format, provider, service, region, account, resource = arn.split(
            ':')
        if service == 'acm' and resource.startswith('certificate/'):
            return ACMCertificate(session, arn)
        elif service == 'iam' and resource.startswith('server-certificate/'):
            return IAMServerCertificate(session, arn)
        else:
            raise Exception('could not find arn', arn)

    # def __new__(cls, *args, **kwargs):
    #   if cls is AWSCertificate:
    #     raise TypeError("base class may not be instantiated")
    #   return object.__new__(cls)

    def __init__(self, *args, **kwargs):
        if '_subclass' not in self.__dict__:
            raise TypeError("base class may not be instantiated")
        CertChain.__init__(self)
        self.load(self.get_raw_certificate())
        ca_cert = self.get_raw_certificate_ca()
        if ca_cert is not None:
            self.load(ca_cert)

    def get_data(self):
        return self._data

    def get_raw_certificate(self):
        return self._certificate

    def get_raw_certificate_ca(self):
        return self._certificate_ca


class ACMCertificate(AWSCertificate):
    @classmethod
    def upload_cert_chain_object(cls, session, cert_name, cert_chain_object):
        client = session.get_acm_client()
        not_after = cert_chain_object.get_certificate().get_not_after().strftime('%Y%m%d')
        subject_key_identifier = cert_chain_object.get_certificate().get_subject_key_id()
        fingerprint = cert_chain_object.get_certificate().x509.digest('sha1').decode('utf-8')
        md5 = cert_chain_object.md5()
        server_cert_name = '{}-{}-{}'.format(cert_name, not_after, md5)
        cert_tags = [
            {
                'Key': 'Name',
                'Value': server_cert_name
            },
            {
                'Key': 'subjectKeyIdentifier',
                'Value': subject_key_identifier
            },
            {
                'Key': 'fingerprint',
                'Value': fingerprint
            },
            {
                'Key': 'notAfter',
                'Value': not_after
            }
        ]
        duplicate_cert = ACMCertificate.find_certs_by_tags(session, cert_tags)
        if duplicate_cert:
            cert_arn = duplicate_cert[0]
            log.info('The Certificate is already exist')
            return cls(session, cert_arn)
        else:
            response = client.import_certificate(
                Certificate=cert_chain_object.get_cert_pem(),
                PrivateKey=cert_chain_object.get_private_key_pem(),
                CertificateChain=cert_chain_object.get_ca_chain_pem()
            )
            cert_arn = response['CertificateArn']
            if cert_arn:
                response = client.add_tags_to_certificate(
                    CertificateArn=cert_arn,
                    Tags=cert_tags
                )
            return cls(session, cert_arn)

    @staticmethod
    def find_certs_by_tags(session, new_cert_tags):
        client = session.get_acm_client()
        certificates = []
        response = client.list_certificates(
            CertificateStatuses=['ISSUED'],
            MaxItems=1000
        )
        certificate_list = response['CertificateSummaryList']
        for certificate in certificate_list:
            cert_arn = certificate['CertificateArn']
            sleep(0.1)
            response = client.list_tags_for_certificate(
                CertificateArn=cert_arn
            )
            cert_tags = response['Tags']
            missing_pair = next(
                (True for pair in new_cert_tags if pair not in cert_tags), False)
            if not missing_pair:
                certificates.append(cert_arn)
        return certificates

    def __init__(self, session, cert_arn):
        self._subclass = ACMCertificate
        self._arn = cert_arn
        self._session = session
        self._data = self._session.get_acm_client().get_certificate(CertificateArn=cert_arn)
        self._certificate = self._data['Certificate']
        self._certificate_ca = self._data['CertificateChain']

        AWSCertificate.__init__(self, session, cert_arn)

    def get_arn(self):
        return self._arn


class IAMServerCertificate(AWSCertificate):
    @classmethod
    def upload_cert_chain_object(cls, session, cert_name, cert_chain_object):
        client = session.get_iam_client()
        not_after = cert_chain_object.get_certificate().get_not_after().strftime('%Y%m%d')
        md5 = cert_chain_object.md5()
        server_cert_name = '{}-{}-{}'.format(cert_name, not_after, md5)
        try:
            response = client.upload_server_certificate(
                ServerCertificateName=server_cert_name,
                CertificateBody=cert_chain_object.get_cert_pem(),
                PrivateKey=cert_chain_object.get_private_key_pem(),
                CertificateChain=cert_chain_object.get_ca_chain_pem()
            )
            cert_arn = response['ServerCertificateMetadata']['Arn']
        except client.exceptions.EntityAlreadyExistsException:
            cert_arn = IAMServerCertificate.compose_arn(
                session, server_cert_name)

        return cls(session, cert_arn)

    @staticmethod
    def compose_arn(session, cert_name):
        return 'arn:aws:iam::{account_id}:server-certificate/{cert_name}'.format(
            account_id=session.get_account_id(),
            cert_name=cert_name
        )

    def __init__(self, session, cert_arn):
        self._subclass = IAMServerCertificate
        self._session = session
        cert_name = cert_arn.rsplit('/', 1)[1]
        self._data = self._session.get_iam_client().get_server_certificate(
            ServerCertificateName=cert_name)['ServerCertificate']
        self._certificate = self._data['CertificateBody']
        self._certificate_ca = self._data.get('CertificateChain', None)

        AWSCertificate.__init__(self, session, cert_arn)

    def get_arn(self):
        return self._data['ServerCertificateMetadata']['Arn']
