import sys
from OpenSSL import SSL
import socket
from datetime import datetime
from datadog_checks.base import AgentCheck
from collections import defaultdict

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

def get_socket_certs(hostname, port):
  dst = (hostname, port)
  ctx = SSL.Context(SSL.SSLv23_METHOD)
  s = socket.create_connection(dst)
  s = SSL.Connection(ctx, s)
  s.set_connect_state()
  s.set_tlsext_host_name(dst[0].encode('latin-1'))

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
        site = instance.get('url').split('//')[1]
        print(site)
        #port = instance.get('port')
        port = 443
        instance_tags = instance.get('tags')
        x509_objects = get_socket_certs(site, port)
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
           print(sans)
           print(remaining_days)
           new_tags = 'certIssuer:{0}'.format(cert_issuer)
           due_date_tag = 'DUE_DATE:{0}'.format(cert_date)
           sans_tag = 'SANs:{0}'.format(sans_data)
           self.gauge(metric, int(remaining_days), tags=instance_tags+[new_tags]+[sans_tag]+[due_date_tag])
        else:
           self.gauge(metric, -1, tags=instance_tags)