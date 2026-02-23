def _dict_diff(old_dict, new_dict):
    old_items = old_dict.items()
    new_items = new_dict.items()

    old_changes = (pair for pair in old_items if pair not in new_items)
    new_changes = (pair for pair in new_items if pair not in old_items)
    return {
        'old': dict(old_changes),
        'new': dict(new_changes),
    }


def vault_socket(name, cert_name, pod_name, port):
    vault_cco = __salt__['certs_vault.get_cert_chain_object'](
        cert_name, pod_name=pod_name)
    socket_cco = __salt__[
        'certs_socket.get_cert_chain_object']('localhost', port)

    vault_summary = vault_cco.get_certs_summary() if vault_cco else {}
    socket_summary = socket_cco.get_certs_summary() if socket_cco else {}
    changes = _dict_diff(socket_summary, vault_summary)
    return {
        'name': name,
        'comment': '',
        'changes': changes,
        'result': vault_cco.compare(socket_cco) if vault_cco and socket_cco else None,
    }
