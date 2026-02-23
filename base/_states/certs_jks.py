def manage_trusted_cert_entries(name, cert_name, jks_path, jks_alias_name, pod_name=None, passphrase='', CN=None):
    return __salt__['certs_jks.manage_trusted_cert_entries'](name, cert_name, jks_path, jks_alias_name, pod_name=pod_name, passphrase=passphrase, CN=CN)
