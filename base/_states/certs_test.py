def vault_socket(name, cert_name, hostname, port, pod_name=None, dont_error=False):
    return __salt__['certs_test.vault_socket'](name, cert_name, hostname, port, pod_name=pod_name, dont_error=dont_error)


def vault_elb(name, cert_name, pod_name=None, scheme="external", dont_error=False):
    return __salt__['certs_test.vault_elb'](name, cert_name, pod_name=pod_name, scheme=scheme, dont_error=scheme)


def vault_jks(name, cert_name, jks_alias, jks_path, jks_passphrase='', pod_name=None, dont_error=False):
    return __salt__['certs_test.vault_jks'](name, cert_name, jks_alias, jks_path, jks_passphrase=jks_passphrase, pod_name=pod_name, dont_error=dont_error)
