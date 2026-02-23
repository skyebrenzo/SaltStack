from sym.certificates.utils import *


def get_cert_chain_params(cert_name, pod_name=None):
    pillar_params = __salt__['pillar.get']('vault:certificates:{cert_name}:parameters'
                                           .format(cert_name=cert_name), {})
    params = {
        'allow_wildcards': pillar_params.get('allow_wildcards', True),
    }
    if pod_name is not None:
        params.update({
            'pod_name': pod_name,
            'pod_env': __salt__['cmdb.get_pod_env'](pod_name),
        })
    return params
