import sys
from OpenSSL import SSL
import socket
from datetime import datetime
from datadog_checks.base import AgentCheck
from collections import defaultdict


import dns
from dns import resolver

resolvers = {
    "internal": dns.resolver.Resolver(),
    "external": dns.resolver.Resolver(),
}
resolvers["external"].nameservers = ["1.1.1.1"]

def get_san_data(x509_obj):
    extension_count = x509_obj.get_extension_count()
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
    sans = extensions_dict.get("subjectAltName", "").strip()
    if not sans:
       return []
    sans_list = [san.strip().split(":") for san in sans.split(",")]
    sans_dict = defaultdict(list)
    for san_type, san_domain in sans_list:
        sans_dict[san_type].append(san_domain)
    return sans_dict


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


def get_dns_info(domain):
    dns_info = {
        zone: {"CNAME": get_cnames(domain, zone), "A": get_a(domain, zone)} for zone in resolvers
    }
    return dns_info

def check_service_type(site):
    cnames = get_cnames(site)
    print("CNAMES:",cnames)
    if len(cnames) > 0:
       for cname in cnames:
           if cname.startswith("agw"):
              a_rec = get_a(site)[0]
              return {"type": 'apigw', "cname": a_rec }
           else:
              return {"type":'external-elb', "cname": cname}
    else:
       arecord = get_a(site)[0]
       return {"type":'external-elb', "cname": arecord}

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

class SSLCheckExpireDays(AgentCheck):

    def check(self, instance):
        metric = "ssl.expire_in_days"
        site = instance.get('url')
        service_type = check_service_type(site)
        port = instance.get('port')
        instance_tags = instance.get('tags')
        cname_info = get_dns_info(site)['external']['CNAME']
        print(cname_info)
        if len(cname_info) > 0:
            x509_objects = get_socket_certs(cname_info[0], port, site)
        else:
            a_dns_info = get_dns_info(site)['external']['A'][0]
            x509_objects = get_socket_certs(a_dns_info, port, site)
        if x509_objects:
            cert_issuer = (x509_objects[0].get_issuer().CN).split(' ')[0]
            print(cert_issuer)
            cert_date = datetime.strptime(x509_objects[0].get_notAfter().decode('ascii'), '%Y%m%d%H%M%SZ')
            today_date = datetime.now()
            time_delta = cert_date - today_date
            remaining_days = str(time_delta).split(' ')[0]
            sans = get_san_data(x509_objects[0])
            for y in sans.values():
               sans_data = ','.join(y)
            print("SANS:", sans_data)
            print(remaining_days)
            new_tags = 'certIssuer:{0}'.format(cert_issuer)
            service_type = 'externaltype:{0}'.format(service_type['type'])
            sans_tag = 'SANs:{0}'.format(sans_data)
            cert_date_tag = 'DUE_DATE:{0}'.format(cert_date)
            self.gauge(metric, int(remaining_days), tags=instance_tags+[new_tags]+[service_type]+[sans_tag]+[cert_date_tag])
        else:
            self.gauge(metric, -1, tags=instance_tags)