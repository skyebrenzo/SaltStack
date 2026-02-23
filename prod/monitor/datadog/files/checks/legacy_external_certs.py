import boto3
import socket
from pprint import pprint
from datetime import datetime
from OpenSSL import SSL
from OpenSSL import crypto
from cryptography import x509
from cryptography.hazmat.backends import default_backend
from datadog_checks.base import AgentCheck
import dns
from dns import resolver
from collections import defaultdict

resolvers = {
    "internal": dns.resolver.Resolver(),
    "external": dns.resolver.Resolver(),
}
resolvers["external"].nameservers = ["1.1.1.1"]

def _decode_component(blist):
    """
    Retrieves KV pairs from X509 components.
    """
    return {k.decode("utf-8"): v.decode("utf-8") for (k, v) in blist}

def get_san_flat(san_data):
        return [item for sublist in san_data.values() for item in sublist]

def get_san_data(x509_obj):
    extension_count = x509_obj.get_extension_count()
    #pprint(extension_count)
    extension_list = []
    for i in range(extension_count):
        exts = x509_obj.get_extension(i)
        extension_list.append(exts)
    extensions_dict = {}
    extensions_critical = {}
    for x in extension_list:
        short_name = x.get_short_name().decode("utf-8")
        try:
          extensions_dict[short_name] = x.__str__()
        except crypto.Error:
          extensions_dict[short_name] = x.get_data()
        extensions_critical[short_name] = x.get_critical()
    #pprint(extensions_dict)
    sans = extensions_dict.get("subjectAltName", "").strip()
    #print("Vijasjsjs",sans)
    if not sans:
       return []
    sans_list = [san.strip().split(":") for san in sans.split(",")]
    sans_dict = defaultdict(list)
    for san_type, san_domain in sans_list:
        sans_dict[san_type].append(san_domain)
    return sans_dict


def get_socket_certs(hostname, port, servername):
  dst = (hostname, port)
  ctx = SSL.Context(SSL.SSLv23_METHOD)
  s = socket.create_connection(dst)
  s = SSL.Connection(ctx, s)
  s.set_connect_state()
  s.set_tlsext_host_name(servername.encode('latin-1'))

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

def check_service_type(site):
    print('site', site)
    cnames = get_cnames(site)
    print('cnames',cnames)
    if cnames:
       for cname in cnames:
           print(cname)
           if cname.startswith("agw"):
              a_rec = get_a(site)[0]
              return {"type": 'apigw', "cname": a_rec }
           else:
             return {"type":'external-elb', "cname": cname}
    else:
      a_rec = get_a(site)[0]
      return {"type": 'apigw', "cname": a_rec}



def get_cnames(domain, resolver="external", recurse=False):
    resolver = resolvers[resolver]
    try:
        ret = []
        answers = [answer.to_text() for answer in resolver.query(domain, "CNAME")]
        while answers and recurse:
            retry_answer = answers.pop(0)
            try:
                answers.extend(
                    [answer.to_text() for answer in resolver.query(retry_answer, "CNAME")]
                )
            except dns.resolver.NoAnswer:
                ret.append(retry_answer)
        return ret if recurse else answers
    except (dns.resolver.NXDOMAIN, dns.resolver.NoAnswer, Exception):
        return []


def get_a(domain, resolver="external"):
    resolver = resolvers[resolver]
    try:
        return sorted([answer.to_text() for answer in resolver.query(domain, "A")])
    except (dns.resolver.NXDOMAIN, dns.resolver.NoAnswer, Exception):
        return []


def get_cert_details_crypt(pem_data):
    cert = x509.load_pem_x509_certificate(pem_data, default_backend())
    print("PEMDATA")
    pprint(type(cert))
    sans_extensions = cert.extensions
    print("sans_extensions",sans_extensions)
    for ext in sans_extensions:
        ext = ext.value
        print("Extensions,",ext)
        if isinstance(ext, x509.SubjectAlternativeName):
           print("sans_extensions:", ext.get_values_for_type(x509.DNSName))
    not_after = cert.not_valid_after
    issuer_value = []
    for x in cert.issuer:
        issuer_value.append(x.value)
    today_date = datetime.now()
    time_delta = not_after - today_date
    remaining_days = str(time_delta).split(' ')[0]
    print(issuer_value[1])
    return { "issuer": issuer_value[1], "remaining_days": int(remaining_days)}

def get_issuer(x590obj):
    issuer = _decode_component(x590obj.get_issuer().get_components())
    return issuer

def get_elb_details(podname, region, profile):
    session = boto3.session.Session(profile_name=profile)
    elb = session.client('elb', region_name=region)
    alb = session.client('elbv2', region_name=region)
    print(podname, region, profile)
    elb_cert_arn = ''
    alb_cert_arn = ''
    cert_type = ''
    try:
       application_lb = alb.describe_load_balancers(Names=[podname])
       elb_arn = application_lb['LoadBalancers'][0]['LoadBalancerArn']
       #alb_cert_arn = alb.describe_listeners(LoadBalancerArn=elb_arn)['Listeners'][0]['Certificates'][0]['CertificateArn']
       cert_arns = alb.describe_listeners(LoadBalancerArn=elb_arn)['Listeners']
       for c_arn in cert_arns:
           #print("Vijay-carn")
           #pprint(cert_arns)
           if c_arn['Port'] == 443:
              alb_cert_arn = c_arn['Certificates'][0]['CertificateArn']

       #print("alb_cert_arn_lengh:", len(alb_cert_arn))
       pprint(alb_cert_arn)
    except Exception as e:
       pass
    try:
      classic_elb = elb.describe_load_balancers(PageSize=400, LoadBalancerNames=[podname])
      for lb in classic_elb["LoadBalancerDescriptions"][0]['ListenerDescriptions']:
          if lb['Listener']['InstancePort'] == 443:
             elb_cert_arn = lb['Listener']['SSLCertificateId']
             if 'acm' in elb_cert_arn:
                 cert_type = 'acm'
             else:
                 cert_type = 'iam'
    except Exception as err:
       print(err)
    if alb_cert_arn:
       return { "elb_cert_arn": alb_cert_arn, "cert_type": "acm"}
    else:
       return { "elb_cert_arn": elb_cert_arn, "cert_type": cert_type}

def get_iam_certs(arn, profile, region):
    session = boto3.session.Session(profile_name=profile)
    cert_session = session.client('iam', region_name=region)
    cert_name = arn.split('/')[1]
    #print("cert_name", cert_name)
    cert_details = cert_session.get_server_certificate(ServerCertificateName=cert_name)
    cert_chain = cert_details['ServerCertificate']['CertificateBody'].encode()
    #print("cert_chain:", cert_chain)
    exp_date = cert_details['ServerCertificate']['ServerCertificateMetadata']['Expiration']
    today_date = datetime.now()
    time_delta = exp_date.replace(tzinfo=None) - today_date
    #pprint(cert_chain)
    #print(type(cert_chain))
    load_cert = crypto.load_certificate(crypto.FILETYPE_PEM, cert_chain)
    #print(type(load_cert))
    #print("LOAD_CERT",load_cert)
    get_sans = get_san_data(load_cert)
    sans = get_san_flat(get_sans)
    print("GET_SANS", sans)
    remaining_days = str(time_delta).split(' ')[0]
    full_details = get_cert_details_crypt(cert_chain)
    full_details['remaining_days'] = int(remaining_days)
    full_details['due_date'] = exp_date
    full_details['SANs'] = ','.join(sans)
    return full_details

def get_cert_details(cert_type, arn, profile, region):
    session = boto3.session.Session(profile_name=profile)
    #cert_session = session.client(cert_type, region_name=region)
    if cert_type == 'acm':
       cert_session = session.client('acm', region_name=region)
       cert_details = cert_session.describe_certificate(CertificateArn=arn)
       sans_data = cert_details['Certificate']['SubjectAlternativeNames']
       san_details = ','.join(sans_data)
       issuer = cert_details['Certificate']['Issuer']
       notafter = cert_details['Certificate']['NotAfter']
       today_date = datetime.now()
       time_delta = notafter.replace(tzinfo=None) - today_date
       remaining_days = str(time_delta).split(' ')[0]
       return { "remaining_days": int(remaining_days), "issuer": issuer, "SANs": san_details, "due_date": notafter}
    else:
       res = get_iam_certs(arn, profile, region)
       return res



class SSLCheckExpireDays(AgentCheck):

    def check(self, instance):
        metric = "ssl.expire_in_days"
        site = instance.get('url').split('//')[1]
        service_type = check_service_type(site)
        print("Vj, svc",service_type)
        pod_name = instance.get('podname')
        pod_region = instance.get('region')
        pod_account = instance.get('cloudaccount')
        instance_tags = instance.get('tags')
        if service_type['type'] == "apigw":
            print('CNAAAAAA:', service_type['cname'])
            x509_objects = get_socket_certs(service_type['cname'], 443, site)
            #cert_issuer = (x509_objects[0].get_issuer().CN).split(' ')[0]
            cert_issuer = get_issuer(x509_objects[0])
            print("Issuer:",cert_issuer)
            cert_date = datetime.strptime(x509_objects[0].get_notAfter().decode('ascii'), '%Y%m%d%H%M%SZ')
            today_date = datetime.now()
            time_delta = cert_date - today_date
            remaining_days = str(time_delta).split(' ')[0]
            sans = get_san_data(x509_objects[0])
            san_data = get_san_flat(sans)
            print("sans:", sans)
            final_san = ','.join(san_data)
            cert_details = {"remaining_days": int(remaining_days),"issuer": cert_issuer['O'], "due_date": cert_date, "SANs": final_san }
        elif service_type['type'] == "external-elb":
            elb_details = get_elb_details(pod_name, pod_region, pod_account)
            print(elb_details)
            cert_details = get_cert_details(elb_details['cert_type'], elb_details['elb_cert_arn'], pod_account, pod_region)
            print(cert_details)
        if cert_details:
           new_tags = 'certIssuer:{0}'.format(cert_details['issuer'])
           service_type = 'SERVICE_NAME:{0}'.format(service_type['type'])
           due_date_tag = "DUE_DATE:{0}".format(cert_details['due_date'])
           sans_tag = "SANS:{0}".format(cert_details['SANs'])
           self.gauge(metric, cert_details['remaining_days'], tags=instance_tags+[new_tags]+[service_type]+[due_date_tag]+[sans_tag])
        else:
          self.gauge(metric, -1, tags=instance_tags)