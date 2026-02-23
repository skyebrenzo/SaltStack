# -*- coding: utf-8 -*-
"""
This file contains modules which provide an interface to the MySQL CMDB database.
"""

from __future__ import absolute_import, print_function, with_statement
from contextlib import contextmanager
import os
import MySQLdb
import logging
log = logging.getLogger(__name__)


class MyDB:
    __conn = {}
    __instance_counter = {}

    def __init__(self, env, account='ro'):
        self.ident = (env, account)

        cmdb_config_path = 'shared/cmdb/mysql-{account}'.format(
            account=account)
        cmdb_config = __salt__['secrets.get'](cmdb_config_path, env=env)

        cls = self.__class__
        cls.__conn[self.ident] = MySQLdb.connect(
            host=cmdb_config['host'],
            port=int(cmdb_config['port']),
            ssl={'ca': cmdb_config['ssl_ca']},
            db=cmdb_config['db'],
            user=cmdb_config['user'],
            passwd=cmdb_config['passwd']
        )
        if self.ident not in cls.__instance_counter:
            cls.__instance_counter[self.ident] = 0
        cls.__instance_counter[self.ident] += 1

    def __del__(self):
        cls = self.__class__
        if cls.__instance_counter[self.ident] <= 0:
            raise Exception(
                'MySQL instance counter is wrong.. implement thread lock?')
        elif cls.__instance_counter[self.ident] == 1:
            cls.__conn[self.ident].close()
        cls.__instance_counter[self.ident] -= 1

    def get_connection(self):
        cls = self.__class__
        return cls.__conn[self.ident]

    @contextmanager
    def get_cursor(self):
        cur = self.get_connection().cursor()
        try:
            yield cur
        finally:
            cur.close()

    def execute(self, q, params=None, commit=False):
        with self.get_cursor() as cur:
            cur.execute(q, params)
            if commit:
                self.get_connection().commit()

    def execute_fetch(self, q, params=None, count=None):
        log.debug(q)
        log.debug(params)
        with self.get_cursor() as cur:
            cur.execute(q, params)
            record = cur.fetchone()
            index = 1
            while record is not None:
                if count is not None and index > count:
                    raise Exception('Query result count does not match.')
                yield record
                record = cur.fetchone()

    def select(self, database, table_name, select_column_list, where_dict=None):
        select = ', \n '.join(['`{}`'.format(s) for s in select_column_list])
        query = '''SELECT {select}
    FROM `{database}`.`{table_name}`'''.format(select=select, database=database, table_name=table_name)
        if where_dict:
            where = ' AND '.join('`{k}`=%({k})s'.format(k=k)
                                 for k in where_dict)
            query += ' WHERE ' + where
        log.debug(query)
        records = self.execute_fetch(query, params=where_dict)
        for record in records:
            yield dict(zip(select_column_list, record))

    def insert(self, database, table_name, insert_dict):
        query = '''INSERT INTO `{database}`.`{table_name}` '''.format(
            database=database, table_name=table_name)
        query += ' (' + ', '.join(['`{k}`'.format(k=k)
                                   for k in insert_dict]) + ') '
        query += ' VALUES (' + ', '.join(['%({k})s'.format(k=k)
                                          for k in insert_dict.keys()]) + ') '
        log.debug(query)
        self.execute(query, params=insert_dict, commit=True)
        query = '''SELECT last_insert_id()'''
        return next(self.execute_fetch(query))[0]

    def update(self, database, table_name, update_dict, where_dict=None):
        query = '''UPDATE `{database}`.`{table_name}` SET \n'''.format(
            database=database, table_name=table_name)
        query += ', \n '.join(['`{k}`=%({k})s'.format(k=k)
                              for k in update_dict])
        params = update_dict.copy()

        if where_dict:
            where = ' AND '.join('`{k}`=%({k})s'.format(k=k)
                                 for k in where_dict)
            query += '\nWHERE ' + where
            params.update(where_dict)

        log.debug(query)
        records = self.execute(query, params=params, commit=True)


def get_mysql_object(env, account='ro'):
    return MyDB(env, account)
