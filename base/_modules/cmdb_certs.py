# -*- coding: utf-8 -*-
"""
This file contains modules which retrieves and updates the CMDB MySQL certificate database schema.
"""

from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)


def create_certificate_ssl_order_entry(pod_env, order_ref, provider_id):
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env, 'admin')
    insert_dict = {
        'order_ref': str(order_ref),
        'provider_id': int(provider_id),
    }
    return db.insert('es_security_DEV', 'certificate_ssl_order', insert_dict)


def create_certificate_ssl_instance_entry(pod_env):
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env, 'admin')
    return db.insert('es_security_DEV', 'certificate_ssl_instance', {})


def update_certificate_ssl_instance_entry(pod_name, pod_env, cert_id, order_id, provider_cert_id, status, common_names):
    client = pod_name.split('-')[0]
    client_rec = __salt__['cmdb.get_client_by_short_name'](pod_env, client)
    cert_name = '{pod_name}-ssl-v4-{cert_id}'.format(
        pod_name=pod_name, cert_id=cert_id),
    log.info("Client record from dataModel...{}".format(client_rec))

    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env, 'admin')

    CONST_STATUS = {
        'ordered': 1,
        'downloaded': 2,
        'retired': 3,
        'expired': 4,
        'revoked': 5,
    }
    update_dict = {
        'order_id': int(order_id),
        'cert_name': str(cert_name),
        'client_id': int(client_rec['id']),
        'provider_cert_id': int(provider_cert_id),
        'status_id': int(CONST_STATUS[status]),
        'common_names': str(common_names),
    }
    where_dict = {
        'id': cert_id,
    }
    db.update('es_security_DEV', 'certificate_ssl_instance',
              update_dict, where_dict)


def get_certificate_ssl_instance_entry(pod_env, cert_id):
    db = __salt__['cmdb_backend_mysql.get_mysql_object'](pod_env)
    select_column_list = [
        'id',
        'cert_name',
        'status_id',
        'client_id',
        'order_id',
        'provider_cert_id',
        'common_names',
        'x509_serial',
        'not_before',
        'not_after',
        'create_timestamp',
        'update_timestamp',
        'created_by',
        'updated_by',
    ]
    where_dict = {
        'id': int(cert_id),
    }
    records = db.select(
        'es_security_DEV', 'certificate_ssl_instance', select_column_list, where_dict)
    return next(records)
