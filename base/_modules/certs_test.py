def _dict_diff(old_dict, new_dict):
    old_items = old_dict.items()
    new_items = new_dict.items()

    old_changes = dict(pair for pair in old_items if pair not in new_items)
    new_changes = dict(pair for pair in new_items if pair not in old_items)
    return {
        'old': old_changes,
        'new': new_changes,
    } if old_changes or new_changes else {}


def vault_socket(name, cert_name, hostname, port, pod_name=None, dont_error=False):
    vault_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    socket_cco = __salt__['certs_socket.get_cert_chain_object'](hostname, port)

    vault_summary = vault_cco.get_certs_summary() if vault_cco else {}
    vault_summary.pop('deployable', None)
    socket_summary = socket_cco.get_certs_summary() if socket_cco else {}
    socket_summary.pop('deployable', None)
    changes = _dict_diff(socket_summary, vault_summary)
    result = vault_cco.compare(
        socket_cco) if vault_cco and socket_cco else None
    result = None if result is False and dont_error is True else result
    return {
        'name': name,
        'comment': '',
        'changes': changes,
        'result': result,
    }


def vault_elb(name, cert_name, pod_name=None, scheme="external", dont_error=False):
    vault_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    elb = __salt__['pod_elb.get_elb_by_pod_name'](pod_name, scheme=scheme)

    if elb is None:
        return {
            'name': name,
            'comment': "No ELB/AGW for this pod, or it cannot be found. Check the DNS record.",
            'changes': {},
            'result': False,
        }

    vault_summary = vault_cco.get_certs_summary() if vault_cco else {}
    vault_summary.pop('deployable', None)
    elb_summary = elb.get_certs_summary().get(443, {})
    elb_summary = {} if not elb_summary.keys(
    ) else elb_summary[elb_summary.keys()[0]]
    elb_summary.pop('deployable', None)
    changes = _dict_diff(elb_summary, vault_summary)
    result = vault_summary == elb_summary if vault_summary and elb_summary else None
    result = None if result is False and dont_error is True else result
    return {
        'name': name,
        'comment': '',
        'changes': changes,
        'result': result,
    }


def vault_disk(name, cert_name, pod_name, hostname):
    pass


def vault_jks(name, cert_name, jks_alias, jks_path, jks_passphrase='', pod_name=None, dont_error=False):
    vault_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    vault_summary = vault_cco.get_certs_info() if vault_cco else {}
    vault_summary.pop('conditions', None)
    vault_summary.pop('params', None)

    jks_named_cco = __salt__['certs_jks.jks_path_to_named_cert_chain_object'](jks_path, passphrase=jks_passphrase)
    if jks_alias not in jks_named_cco:
        return {
            'name': name,
            'comment': "Could not find alias in JKS keystore.",
            'changes': {},
            'result': False,
        }
    jks_summary = jks_named_cco[jks_alias].get_certs_info()
    jks_summary.pop('conditions', None)
    jks_summary.pop('params', None)

    changes = _dict_diff(jks_summary, vault_summary)
    result = vault_summary == jks_summary if vault_summary and jks_summary else None
    result = None if result is False and dont_error is True else result
    return {
        'name': name,
        'comment': '',
        'changes': changes,
        'result': result,
    }
