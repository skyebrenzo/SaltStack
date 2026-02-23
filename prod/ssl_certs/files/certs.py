import requests, json, traceback, yaml

class Cert:
  base_url = 'https://api.digicert.com/'
  headers = {'Content-Type' : 'application/vnd.digicert.rest-v1+json'}
  username = '133155'
  password = 'n6px2psb83svlvzp0s001rh3mrcq7r87'

  def gen_csr(self, common_name, out_dir, filename_root):
    try:
      import OpenSSL
  
      key = OpenSSL.crypto.PKey()
      key.generate_key(OpenSSL.crypto.TYPE_RSA, 2048)
  
      req = OpenSSL.crypto.X509Req()
      req.get_subject().CN = common_name
      req.set_pubkey(key)
      req.sign(key, 'sha1')
  
      # Write private key
      private_key = OpenSSL.crypto.dump_privatekey(OpenSSL.crypto.FILETYPE_PEM, key)
      # Write request
      csr = OpenSSL.crypto.dump_certificate_request(OpenSSL.crypto.FILETYPE_PEM, req)
  
      self.file_writelines(filename=out_dir + filename_root + "-key.pem", data=private_key)
      self.file_writelines(filename=out_dir + filename_root + "-csr.pem", data=csr)
    except ImportError:
      print "Cannot create CSR. OpenSSL python library is not available"
      raise
    except FileExistsError:
      print "Cannot create CSR. One already exists"
      raise
    except Exception, err:
      print traceback.format_exc()
  
  def order(self, out_dir, filename_root, order_id=None):
    try:
      url = self.base_url + 'order/' + order_id
      r = requests.get(url=url, headers=self.headers, auth=(self.username, self.password))
      if r.status_code != 200:
        print 'Error retrieving certificate order_id {0}.\n  {1}'.format(order_id, r.text)
      else:
        with open(out_dir + filename_root + '-order_info.txt', 'w') as f:
          f.write(yaml.safe_dump(r.json()))
    except Exception, err:
      print traceback.format_exc()

  def download(self, order_id, filename_root, out_dir):
    try:
      url = self.base_url + 'order/' + order_id + '/certificate'
      r = requests.get(url=url, headers=self.headers, auth=(self.username, self.password))
      if r.status_code != 200:
        print 'Error downloading certificates order_id {0}.\n  {1}'.format(order_id, r.text)
      else:
        certificate = r.json()['certs']['certificate']
        intermediate = r.json()['certs']['intermediate']
        root = r.json()['certs']['root']
        pkcs7 = r.json()['certs']['pkcs7']
        serial = r.json()['serial']
        self.file_writelines(filename=out_dir + filename_root + '-intermediate.pem', data=intermediate)
        self.file_writelines(filename=out_dir + filename_root + '-certificate.pem', data=certificate)
        self.file_writelines(filename=out_dir + filename_root + '-serial.txt', data=serial)
        self.file_writelines(filename=out_dir + filename_root + '-root.pem', data=root)
        self.file_writelines(filename=out_dir + filename_root + '-all.p7b', data=pkcs7)
    except Exception, err:
      print traceback.format_exc()

  def new(self, common_name, out_dir, filename_root):
    try:
      self.gen_csr(common_name=common_name, out_dir=out_dir, filename_root=filename_root)
      csr_list = self.file_readlines(filename= out_dir + filename_root + "-csr.pem")
      csr_str = ''.join(csr_list)
    except (ImportError, FileExistsError):
      print "Error generating new CSR for {0}.".format(common_name)
    else:
      data = {
        "server_type": "2",
        "validity": "2",
        "common_name": common_name,
        "org_name": "Symphony Communication Services, LLC",
        "org_addr1": "555 College Avenue",
        "org_city": "Palo Alto",
        "org_state": "California",
        "org_zip": "94306",
        "org_country": "US",
        "org_contact_firstname": "Nacho",
        "org_contact_lastname": "Rovirosa",
        "org_contact_email": "nacho@symphony.com",
        "org_contact_telephone": "408-836-2367",
        "csr": csr_str
      }
      url = self.base_url + 'order/ssl'
      r = requests.post(url=url, headers=self.headers, data=json.dumps(data), auth=(self.username, self.password))
      if r.status_code != 201:
        print 'Error requesting new certificate for {0} to Digicert.'.format(common_name)
      else:
        with open(out_dir + filename_root + '-order_id.txt', 'w') as f:
          f.write(yaml.safe_dump(r.json()))
        print r.json()['order_id']


  def reissue(self, order_id, common_name):
    self.gen_csr(common_name=common_name)
    # CSR info
    txt_file = open(common_name + '-csr.pem', 'r')
    csr_list = txt_file.readlines()
    csr_str = ''.join(csr_list)
    txt_file.close()
    print(csr_str)

    data = {
      "server_type": "2",
      "csr": csr_str
    }
    url = self.base_url + 'order/' + order_id
    headers = self.headers
    headers['X-HTTP-Method-Override'] = 'REISSUE'
    print data
    r = requests.post(url=url, headers=headers, data=json.dumps(data), auth=(self.username, self.password))
    print r.status_code, r.text
    added_names = r.json()['pending_name_changes']['added_names']
    dropped_names = r.json()['pending_name_changes']['dropped_names']
    print 'added_names: ' + ', '.join(added_names), ' :: dropped_names: ' + ', '.join(dropped_names)
 

  def upload_cert(self, profile_name, region_name, out_dir, filename_root):
    try:
      import boto.iam
      conn_iam = boto.iam.connect_to_region(profile_name=profile_name, region_name=region_name)
      private_key = self.file_readlines(filename = out_dir + filename_root + "-key.pem")
      cert_body = self.file_readlines(filename = out_dir + filename_root + "-certificate.pem")
      cert_chain = self.file_readlines(filename = out_dir + filename_root + "-intermediate.pem")
      cert_name = filename_root
      response = conn_iam.upload_server_cert(cert_name=cert_name, cert_body=cert_body, private_key=private_key, cert_chain=cert_chain, path="/")
      print json.dumps(response)
    except IOError:
      print "Failed to upload SSL certificate to AWS. Missing file(s)."
    except Exception, err:
      print "Failed to upload the SSL certificate to the AWS account"
      if err.error_code in ["EntityAlreadyExists", "KeyPairMismatch", "MalformedCertificate"]:
        print "  {0} :: {1}".format(err.error_code, err.message)
      else:
        print traceback.format_exc()

  def get_cert_arn(self, profile_name="symphony-aws-dev", region_name="us-east-1", cert_name="dev14.symphony.com"):
    import boto.iam
    conn_iam = boto.iam.connect_to_region(profile_name=profile_name, region_name=region_name)

    try:
      response = conn_iam.get_server_certificate(cert_name=cert_name)
      arn = response['get_server_certificate_response']['get_server_certificate_result']['server_certificate']['server_certificate_metadata']['arn']
      print arn
      return arn 
    except Exception, err:
      print traceback.format_exc()

  def delete_cert(self, profile_name, region_name, filename_root):
    try:
      import boto.iam
      conn_iam = boto.iam.connect_to_region(profile_name=profile_name, region_name=region_name)
      cert_name = filename_root
      response = conn_iam.delete_server_cert(cert_name=cert_name)
      if response:
        print "SSL Certificate {0} deleted successfully".format(filename_root)
    except Exception, err:
      print "Failed to delete the SSL certificate %s from the AWS account" % cert_name
      if err.error_code in ["DeleteConflict", "NoSuchEntity"]:
        print "  {0} :: {1}".format(err.error_code, err.message)
      else:
        print traceback.format_exc()

  def list_certs(self, profile_name="symphony-aws-dev", region_name="us-east-1"):
    try:
      import boto.iam
      conn_iam = boto.iam.connect_to_region(profile_name=profile_name, region_name=region_name)
      response = conn_iam.list_server_certs()
      certs_list = response['list_server_certificates_response']['list_server_certificates_result']['server_certificate_metadata_list']
      certs_name = [ "  " + cert['server_certificate_name'] for cert in certs_list ]
      print "AWS Account: %s. List of SSL certificates names:" % profile_name
      print "\n".join(certs_name)
    except Exception, err:
      print traceback.format_exc()

  def set_cert(self, profile_name="symphony-aws-dev", region_name="us-east-1", lb_name="dev14", cert_name=""): 
    import boto.ec2.elb
    conn_elb = boto.ec2.elb.connect_to_region(profile_name=profile_name, region_name=region_name)

    lb_port = 443
    try:
      ssl_arn = self.get_cert_arn(profile_name=profile_name, region_name=region_name, cert_name=cert_name)
      response = conn_elb.set_lb_listener_SSL_certificate(lb_name=lb_name, lb_port=lb_port, ssl_certificate_id=ssl_arn)
      if response:
        print "SSL Certificate updated successfully. ELB: %s. Cert: %s" % (lb_name, cert_name)
      else:
        print "SSL Certificate wasn't updated"
    except Exception, err:
      print traceback.format_exc()

  def file_writelines(self, filename, data):
    import os.path
    if os.path.isfile(filename):
      raise FileExistsError("File {0} already exists".format(filename))
    try:
      with open(name=filename, mode="w") as f:
        f.writelines(data)
      f.close()
    except Exception, err:
      print traceback.format_exc()

  def file_readlines(self, filename):
    try:
      with open(filename) as f:
        l = f.readlines()
        return ''.join(l)
    except IOError:
      print "File {0} doesn't exist.".format(filename)
      raise
    except Exception, err:
      print traceback.format_exc()

class FileExistsError(Exception):
  def __init__(self, value):
    self.value = value
  def __str__(self):
    return repr(self.value)

if __name__ == '__main__':
  import argparse

  parser = argparse.ArgumentParser(description="Manage SSL certificates")
  parser.add_argument("--action", help="Select the action to make", default="order", choices=["order", "download", "new", "reissue", "gen_csr", "upload_cert", "set_cert", "get_cert_arn", "delete_cert", "list_certs"])
  parser.add_argument("--order_id", help="Certificate order ID. Ex.: 00859203", default="1")
  parser.add_argument("--common_name", help="Certificate Common Name. Ex.: corporate.symphony.com", default="")
  parser.add_argument("--cert_name", help="AWS Certificate name. Ex.: symphony-wildcard-com", default="")
  parser.add_argument("--profile_name", help="AWS profile name. Ex.: symphony-aws-dev", default="symphony-aws-dev")
  parser.add_argument("--region_name", help="AWS Region name. Ex.: us-east-1", default="us-east-1")
  parser.add_argument("--lb_name", help="AWS ELB name. Ex.: dev14", default="")
  parser.add_argument("--out_dir", help="Output directory for certificates. Ex.: /data/salt/_a_binaries/certs/", default="/data/salt/_a_binaries/certs/")
  parser.add_argument("--filename_root", help="Root part of the certificate file names. Ex.: sym-dev14-dev-chat-glb-1-1-1", default="")
  parser.add_argument("--debug", action="store_true", help="source level debug on")

  args = parser.parse_args()
  action = args.action
  order_id = args.order_id
  common_name = args.common_name
  cert_name = args.cert_name
  profile_name = args.profile_name
  region_name = args.region_name
  lb_name = args.lb_name
  out_dir = args.out_dir
  filename_root = args.filename_root

  if args.debug:
    import pdb; pdb.set_trace()

  try:
    if action == "order":
      Cert().order(order_id=order_id, out_dir=out_dir, filename_root=filename_root)
    elif action == "download":
      Cert().download(order_id=order_id, out_dir=out_dir, filename_root=filename_root)
    elif action == "new":
      Cert().new(common_name=common_name, out_dir=out_dir, filename_root=filename_root)
    elif action == "reissue":
      Cert().reissue(order_id=order_id, common_name=common_name)
    elif action == "gen_csr":
      Cert().gen_csr(common_name=common_name, out_dir=out_dir, filename_root=filename_root)
    elif action == "upload_cert":
      Cert().upload_cert(profile_name=profile_name, region_name=region_name, out_dir=out_dir, filename_root=filename_root)
    elif action == "set_cert":
      Cert().set_cert(profile_name=profile_name, region_name=region_name, lb_name=lb_name, cert_name=cert_name)
    elif action == "get_cert_arn":
      Cert().get_cert_arn(profile_name=profile_name, region_name=region_name, cert_name=cert_name)
    elif action == "delete_cert":
      Cert().delete_cert(profile_name=profile_name, region_name=region_name, filename_root=filename_root)
    elif action == "list_certs":
      Cert().list_certs(profile_name=profile_name, region_name=region_name)
  except FileExistsError:
    pass
  except Exception, err:
    print err
    print traceback.format_exc()
  finally:
    pass
