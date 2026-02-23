#!/usr/bin/env python
"""
Copyright 2020 Symphony, Inc. or its affiliates.<br>
All Rights Reserved.

Description
-----------
 - this script is a command wrapper for the HBase Shell
 - this script can perform "bulk" operations across multiple tables
 - tasks like: bulk snapshots, bulk cloning of tables, etc.

Examples:
---------
 - hbcmd.py tables --help
 - hbcmd.py tables --list-tables
 - hbcmd.py tables --enable-table-replication
 - hbcmd.py all-tables --describe-all-tables
 - hbcmd.py snapshots --list-marked-snapshots
 - hbcmd.py snapshots --restore-marked-snapshots
 - hbcmd.py all-snapshots --list-all-snapshots
 - hbcmd.py clone --clone-tables

Author: jerome (jetpak)<br>
Email:  jerome@symphony.com
"""

import argparse
import ast
import pexpect
import re
import sys

from datetime import date

DEFAULT_NAMESPACE = 'default'
DEFAULT_MARKER = 'hbcmd'
DEFAULT_SUFFIX = '2020-01-01'


class HBaseCommander:
    """
    Class to Encapsulate the hbase shell tool

    Attributes
    ----------
    - _hshell : hbase shell process
    - _ns : table namespace
    - _ns_tables : string array of all table names for this namespace
    - _ns_all_tables : string array of all table names for all namespaces
    - _prompt : string literal for hbase shell prompt
    """
    _hshell = None
    _ns = DEFAULT_NAMESPACE
    _ns_tables = []
    _all_tables = []
    _prompt = 'hbase\(main\).*> '

    def __init__(self):
        """
        Constructor for the HBaseCommander object
        """
        self._hshell = pexpect.spawn('hbase shell', timeout=20)
        self._hshell.expect(self._prompt)

    # --------------------------------------------------------------------------
    # Namespace Methods
    # --------------------------------------------------------------------------

    def list_namespaces(self):
        """
        Lists all table namespaces<br>
        :return: None
        """
        namespaces = []
        self._hshell.sendline("list_namespace")
        self._hshell.expect(self._prompt)

        # _hshell.before is everything before the expect match string
        before_array = self._hshell.before.split('\r\n')
        for line in before_array:
            if not line:
                continue
            if line.startswith('list_namespace'):
                continue
            if line.startswith('NAMESPACE'):
                continue
            if line.startswith('SLF4J'):
                continue
            if 'row(s)' in line:
                continue
            namespaces.append(line.strip().rstrip())

        for name in namespaces:
            print(name)

    def create_namespace(self, namespace):
        """
        Creates a new table namespace<br>
        :param namespace: Table Namespace<br>
        :return: None
        """
        if not namespace:
            print("ERROR: create_namespace(): namespace must be specified")
            return

        if self.check_namespace(namespace):
            print("WARNING: namespace already exists: {}".format(namespace))
            return

        print("creating namespace: {}".format(namespace))
        self._hshell.sendline("create_namespace '{}'".format(namespace))
        self._hshell.expect(self._prompt)

    def drop_namespace(self, namespace):
        """
        Drops a table namespace<br>
        :param namespace: Table Namespace<br>
        :return: None
        """
        if not namespace:
            print("ERROR: drop_namespace(): namespace must be specified")
            return

        if not self.check_namespace(namespace):
            print("WARNING: namespace does not exist: {}".format(namespace))
            return

        print("dropping namespace: {}".format(namespace))
        self._hshell.sendline("drop_namespace '{}'".format(namespace))
        self._hshell.expect(self._prompt)

    def check_namespace(self, namespace=DEFAULT_NAMESPACE):
        """
        Checks a table namespace<br>
        :param namespace: Table Namespace<br>
        :return: None
        """
        if not namespace:
            print("ERROR: check_namespace: namespace must be specified")
            return

        self._hshell.sendline("list_namespace '{}'".format(namespace))
        self._hshell.expect(self._prompt)

        before_array = self._hshell.before.split('\r\n')
        for line in before_array:
            if not line:
                continue
            if line.startswith('list_namespace'):
                continue
            if line.startswith('NAMESPACE'):
                continue
            if 'row(s)' in line:
                continue

            # print("checking for namespace: {}".format(namespace))
            namespace_match = re.search(r'{}'.format(namespace), line)
            if namespace_match:
                return True
            else:
                continue
        # print("namespace not found: {}".format(namespace))
        return False

    # --------------------------------------------------------------------------
    # Table Methods
    # --------------------------------------------------------------------------

    def get_tables(self):
        """
        Returns a list of table names for a table namespace<br>
        :return: List of Table Names
        """
        return self._ns_tables

    def get_all_tables(self):
        """
        Returns a list of all tables names for all table namespaces<br>
        :return: List of All Table Names
        """
        return self._all_tables

    def set_tables(self, namespace=DEFAULT_NAMESPACE):
        """
        Sets the list of tables names for a given table namespace<br>
        :param namespace: Table Namespace
        :return: None
        """
        self._ns = namespace
        self._ns_tables = []
        self._hshell.sendline("list_namespace_tables '{}'".format(namespace))
        self._hshell.expect(self._prompt)

        # _hshell.before is everything before the expect match string
        before_array = self._hshell.before.split('\r\n')
        for line in before_array:
            if not line:
                continue
            if line.startswith('list_namespace_tables'):
                continue
            if line.startswith('TABLE'):
                continue
            if line.startswith('SLF4J'):
                continue
            if 'row(s)' in line:
                continue
            self._ns_tables.append(line.strip().rstrip())

    def set_all_tables(self):
        """
        Sets the list of all table names for all table namespaces<br>
        :return: none
        """
        self._hshell.sendline('list')
        self._hshell.expect(self._prompt)

        tables_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if tables_array_string:
            tables_array = tables_array_string.group(0)
            tables_array = tables_array[len('=> '):]
            self._all_tables = ast.literal_eval(tables_array)

    def list_tables(self):
        """
        Prints out the list of all table names for a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            print("{}:{}".format(self._ns, table))

    def list_all_tables(self):
        """
        Prints out the list of all table names for all table namespaces<br>
        :return: None
        """
        for table in self._all_tables:
            print(table)

    def describe_tables(self):
        """
        Describes all tables for a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            self._hshell.sendline("describe '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)
            print('')
            print('------------------------')
            print(self._hshell.before.rstrip())

    def describe_all_tables(self):
        """
        Describes all tables for all table namespaces<br>
        :return: None
        """
        for table in self._all_tables:
            self._hshell.sendline("describe '{}'".format(table))
            self._hshell.expect(self._prompt)
            print('')
            print('------------------------')
            print(self._hshell.before.rstrip())

    def count_tables(self):
        """
        Counts all tables for a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            self._hshell.sendline("count '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)
            print('')
            print('------------------------')
            print(self._hshell.before.rstrip())

    def count_all_tables(self):
        """
        Counts all tables for all table namespaces<br>
        :return: None
        """
        for table in self._all_tables:
            self._hshell.sendline("count '{}'".format(table))
            self._hshell.expect(self._prompt)
            print('')
            print('------------------------')
            print(self._hshell.before.rstrip())

    def clone_tables(self, source_namespace, target_namespace, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Clones all tables in source_namespace to target_namespace<br>
        Both Source and Target Namespaces must exist before calling<br>
        :param source_namespace: Source Table Namespace<br>
        :param target_namespace: Target Table Namespace<br>
        :param marker: Snapshot Name Marker<br>
        :param suffix: Snapshot Name Suffix<br>
        :return: None
        """
        if not self.check_namespace(source_namespace):
            print("ERROR: clone_tables(): source namespace does not exist: {}".format(source_namespace))
            return

        if not self.check_namespace(target_namespace):
            print("ERROR: clone_tables(): target namespace must be created first: {}".format(target_namespace))
            return

        print("clone_tables: source: {} target: {}".format(source_namespace, target_namespace))
        print("clone_tables: marker: {} suffix: {}".format(marker, suffix))

        print("setting tables")
        self.set_tables(source_namespace)

        print("snapshotting tables")
        self.snapshot_tables(marker, suffix)

        print("cloning tables")
        for table in self._ns_tables:
            print("clone_snapshot '{}-{}-{}-{}', '{}:{}'".format(source_namespace, table, marker, suffix,
                                                                 target_namespace, table))
            sys.stdout.flush()
            self._hshell.sendline(
                "clone_snapshot '{}-{}-{}-{}', '{}:{}'".format(source_namespace, table, marker, suffix,
                                                               target_namespace, table))
            self._hshell.expect(self._prompt)

    def enable_tables(self):
        """
        Enables replication for all tables in a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            print("enabling table: {}:{}".format(self._ns, table))
            self._hshell.sendline("enable '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)

    def disable_tables(self):
        """
        Disables replication for all tables in a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            print("disabling table: {}:{}".format(self._ns, table))
            self._hshell.sendline("disable '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)

    def drop_tables(self):
        """
        Drops all tables in a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            print("dropping table: {}:{}".format(self._ns, table))
            self._hshell.sendline("drop '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)

    def set_replication_scope_on_table(self, namespace, table, rep_enable=False):
        """
        Sets REPLICATION_SCOPE for the specified table<br>
        :param namespace: Table Namespace<br>
        :param table: Table Name<br>
        :param rep_enable: Boolean<br>
        :return: None
        """
        if rep_enable:
            rep_scope = '1'
        else:
            rep_scope = '0'

        self._hshell.sendline("describe '{}:{}'".format(namespace, table))
        self._hshell.expect(self._prompt)

        print
        print('------------------------')
        print(self._hshell.before)

        cf_name_list = []
        before_array = self._hshell.before.split('\r\n')
        for line in before_array:
            if not line:
                continue
            if line.startswith('describe'):
                continue
            if line.startswith('Table'):
                continue
            if line.startswith("{}".format(table)):
                continue
            if line.startswith('COLUMN'):
                continue
            if line.startswith('{NAME =>'):
                # NOTE: this line is only the partial {NAME line
                line_arr = line.split(',')

                # {NAME => 'a'
                cf_name_arr = line_arr[0].split(' => ')

                # 'a'
                cf_name = cf_name_arr[1]
                cf_name_list.append(re.sub("'", '', cf_name))

        # set replication scope for each column family name
        for name in cf_name_list:
            alter_line = "alter '{0}:{1}', {{NAME => '{2}', REPLICATION_SCOPE => '{3}' }}".format(namespace, table,
                                                                                                  name, rep_scope)
            print(alter_line)
            sys.stdout.flush()
            self._hshell.sendline(alter_line)
            self._hshell.expect(self._prompt)

    def set_replication_scope(self, rep_enable=False):
        """
        Sets REPLICATION_SCOPE for all tables in table namespace<br>
        :param rep_enable: Boolean<br>
        :return: None
        """
        for table in self._ns_tables:
            self.set_replication_scope_on_table(self._ns, table, rep_enable)

    def major_compact(self):
        """
        Executes Major Compaction for all tables in a table namespace<br>
        :return: None
        """
        for table in self._ns_tables:
            print("compacting table: {}:{}".format(self._ns, table))
            self._hshell.sendline("major_compact '{}:{}'".format(self._ns, table))
            self._hshell.expect(self._prompt)

    # --------------------------------------------------------------------------
    # Snapshot Methods
    # --------------------------------------------------------------------------

    def snapshot_tables(self, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Creates snapshot of all tables in a table namespace<br>
        :param marker: Snapshot Name Marker<br>
        :param suffix: Snapshot Name Suffix<br>
        :return: None
        """
        for table in self._ns_tables:

            if self._ns == DEFAULT_NAMESPACE:
                print("snapshotting table: {} as default-{}-{}-{}".format(table, table, marker, suffix))
                self._hshell.sendline("snapshot '{}', 'default-{}-{}-{}'".format(table, table, marker, suffix))
            else:
                print(
                    "snapshotting table: {}:{} as {}-{}-{}-{}".format(self._ns, table, self._ns, table, marker, suffix))
                self._hshell.sendline(
                    "snapshot '{}:{}', '{}-{}-{}-{}'".format(self._ns, table, self._ns, table, marker, suffix))

            sys.stdout.flush()
            self._hshell.expect(self._prompt)

    def list_marked_snapshots(self, namespace=DEFAULT_NAMESPACE, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Lists all snapshots for a table namespace matching a marker and suffix<br>
        :param namespace: Table Namespace<br>
        :param marker: Snapshot Name Marker<br>
        :param suffix: Snapshot Name Suffix<br>
        :return: None
        """
        self._hshell.sendline("list_snapshots '{}.*{}.*{}'".format(namespace, marker, suffix))
        self._hshell.expect(self._prompt)

        all_names = []
        names_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if names_array_string:
            names_array = names_array_string.group(0)
            names_array = names_array[len('=> '):]
            all_names = ast.literal_eval(names_array)

        for name in all_names:
            print(name)

    def list_all_marked_snapshots(self, marker=DEFAULT_MARKER):
        """
        Lists all snapshots matching a marker<br>
        :param marker: Snapshot Name Marker<br>
        :return: None
        """
        self._hshell.sendline("list_snapshots '.*{}.*'".format(marker))
        self._hshell.expect(self._prompt)

        all_names = []
        names_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if names_array_string:
            names_array = names_array_string.group(0)
            names_array = names_array[len('=> '):]
            all_names = ast.literal_eval(names_array)

        for name in all_names:
            print(name)

    def list_all_snapshots(self):
        """
        Lists all snapshots regardless of namespace, marker or suffix<br>
        :return: None
        """
        self._hshell.sendline("list_snapshots")
        self._hshell.expect(self._prompt)

        all_names = []
        names_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if names_array_string:
            names_array = names_array_string.group(0)
            names_array = names_array[len('=> '):]
            all_names = ast.literal_eval(names_array)

        for name in all_names:
            print(name)

    def restore_marked_snapshots(self, namespace=DEFAULT_NAMESPACE, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Restores all snapshots for a table namespace matching a marker and suffix<br>
        :param namespace: Table Namespace
        :param marker: Snapshot Name Marker
        :param suffix: Sanpshot Name Suffix
        :return: None
        """
        if not self.check_namespace(namespace):
            print("ERROR: restore_tables(): target namespace must be created first: {}".format(namespace))
            return

        self._hshell.sendline("list_snapshots '{}.*{}.*{}'".format(namespace, marker, suffix))
        self._hshell.expect(self._prompt)

        all_names = []
        names_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if names_array_string:
            names_array = names_array_string.group(0)
            names_array = names_array[len('=> '):]
            all_names = ast.literal_eval(names_array)

        for name in all_names:
            print("restore_snapshot '{}'".format(name))
            sys.stdout.flush()
            self._hshell.sendline("restore_snapshot '{}'".format(name))
            self._hshell.expect(self._prompt)

    def export_marked_snapshots(self, namespace=DEFAULT_NAMESPACE, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Exports all snapshots for a table namespace matching a marker and suffix<br>
        Current: only outputs ExportSnapshot commands to be run in a bash shell<br>
        TBD: eventually, will execute ExportSnapshot in subprocess<br>
        :param namespace: Table Namespace<br>
        :param marker: Snapshot Name Marker<br>
        :param suffix: Snapshot Name Suffix<br>
        :return: None
        """
        self._hshell.sendline("list_snapshots '{}-.*{}.*{}'".format(namespace, marker, suffix))
        self._hshell.expect(self._prompt)

        all_names = []
        names_array_string = re.search(r'=> \[.*\]', self._hshell.before)
        if names_array_string:
            names_array = names_array_string.group(0)
            names_array = names_array[len('=> '):]
            all_names = ast.literal_eval(names_array)

        export_snapshot = "hbase org.apache.hadoop.hbase.snapshot.ExportSnapshot"
        remote_url = 'hdfs://sym-infra-dev-cdh-master1.symphony.com:8020/hbase'
        for name in all_names:
            print("{} -snapshot {} -copy-to {}".format(export_snapshot, name, remote_url))

    def delete_marked_snapshots(self, namespace=DEFAULT_NAMESPACE, marker=DEFAULT_MARKER, suffix=DEFAULT_SUFFIX):
        """
        Deletes all snapshots for a table namespace matching a marker and suffix<br>
        :param namespace: Table Namespace<br>
        :param marker: Snapshot Name Marker<br>
        :param suffix: Snapshot Name Suffix<br>
        :return: None
        """
        print("delete_all_snapshot '{}.*{}.*{}'".format(namespace, marker, suffix))
        self._hshell.sendline("delete_all_snapshot '{}.*{}.*{}'".format(namespace, marker, suffix))
        self._hshell.expect('(y/n)?')
        self._hshell.sendline('y')
        self._hshell.expect(self._prompt)

    def delete_all_marked_snapshots(self, marker=DEFAULT_MARKER):
        """
        Deletes all snapshots matching a marker<br>
        :param marker: Snapshot Name Marker<br>
        :return: None
        """
        print("delete_all_snapshot '.*{}.*'".format(marker))
        self._hshell.sendline("delete_all_snapshot '.*{}.*'".format(marker))
        self._hshell.expect('(y/n)?')
        self._hshell.sendline('y')
        self._hshell.expect(self._prompt)

    def delete_all_snapshots(self):
        """
        Deletes all snapshots regardless of namespace, marker or suffix<br>
        :return: None
        """
        print("delete_all_snapshot '.*'")
        self._hshell.sendline("delete_all_snapshot '.*'")
        self._hshell.expect('(y/n)?')
        self._hshell.sendline('y')
        self._hshell.expect(self._prompt)


def handle_namespace_command(argsvars):
    """
    Handles all CLI arguments for the **namespace** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    if 'list-namespaces' in argsvars and argsvars['list-namespaces']:
        hbcmd.list_namespaces()

    elif 'check-namespace' in argsvars and argsvars['check-namespace']:
        if isinstance(argsvars['check-namespace'], basestring):
            if hbcmd.check_namespace(argsvars['check-namespace']):
                print("namespace: {} exists".format(argsvars['check-namespace']))
            else:
                print("namespace: {} does not exist".format(argsvars['check-namespace']))
        else:
            print("ERROR: missing namespace")

    elif 'create-namespace' in argsvars and argsvars['create-namespace']:
        if isinstance(argsvars['create-namespace'], basestring):
            if argsvars['create-namespace'] == 'default':
                print("ERROR: unable to create default namespace")
            elif argsvars['create-namespace'] == 'hbase':
                print("ERROR: unable to create hbase namespace")
            else:
                hbcmd.create_namespace(argsvars['create-namespace'])
        else:
            print("ERROR: missing namespace")

    elif 'drop-namespace' in argsvars and argsvars['drop-namespace']:
        if isinstance(argsvars['drop-namespace'], basestring):
            if argsvars['drop-namespace'] == 'default':
                print("ERROR: unable to drop default namespace")
            elif argsvars['drop-namespace'] == 'hbase':
                print("ERROR: unable to drop hbase namespace")
            else:
                hbcmd.drop_namespace(argsvars['drop-namespace'])
        else:
            print("ERROR: missing namespace")

    else:
        print("WARNING: unknown sub-command args")


def handle_tables_command(argsvars):
    """
    Handles all CLI arguments for the **tables** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    namespace = DEFAULT_NAMESPACE
    if 'namespace' in argsvars:
        namespace = argsvars['namespace']

    hbcmd.set_tables(namespace)

    if 'list-tables' in argsvars and argsvars['list-tables']:
        hbcmd.list_tables()

    elif 'describe-tables' in argsvars and argsvars['describe-tables']:
        hbcmd.describe_tables()

    elif 'count-tables' in argsvars and argsvars['count-tables']:
        hbcmd.count_tables()

    elif 'enable-tables' in argsvars and argsvars['enable-tables']:
        hbcmd.enable_tables()

    elif 'disable-tables' in argsvars and argsvars['disable-tables']:
        hbcmd.disable_tables()

    elif 'drop-tables' in argsvars and argsvars['drop-tables']:
        hbcmd.drop_tables()

    elif 'enable-table-replication' in argsvars and argsvars['enable-table-replication']:
        hbcmd.set_replication_scope(True)

    elif 'disable-table-replication' in argsvars and argsvars['disable-table-replication']:
        hbcmd.set_replication_scope(False)

    elif 'major-compact' in argsvars and argsvars['major-compact']:
        hbcmd.major_compact()

    else:
        print("WARNING: unknown sub-command args")


def handle_all_tables_command(argsvars):
    """
    Handles all CLI arguments for the **all-tables** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    if 'list-all-tables' in argsvars and argsvars['list-all-tables']:
        hbcmd.set_all_tables()
        hbcmd.list_all_tables()

    elif 'describe-all-tables' in argsvars and argsvars['describe-all-tables']:
        hbcmd.set_all_tables()
        hbcmd.describe_all_tables()

    elif 'count-all-tables' in argsvars and argsvars['count-all-tables']:
        hbcmd.set_all_tables()
        hbcmd.count_all_tables()

    else:
        print("WARNING: unknown sub-command args")


def handle_snapshots_command(argsvars):
    """
    Handles all CLI arguments for the **snapshots** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    namespace = DEFAULT_NAMESPACE
    marker = DEFAULT_MARKER
    suffix = DEFAULT_SUFFIX

    if 'namespace' in argsvars:
        namespace = argsvars['namespace']

    if 'marker' in argsvars and argsvars['marker']:
        marker = argsvars['marker']

    if 'suffix' in argsvars and argsvars['suffix']:
        suffix = argsvars['suffix']

    if 'snapshot-tables' in argsvars and argsvars['snapshot-tables']:
        hbcmd.set_tables(namespace)
        hbcmd.snapshot_tables(marker, suffix)

    elif 'list-marked-snapshots' in argsvars and argsvars['list-marked-snapshots']:
        hbcmd.list_marked_snapshots(namespace, marker, suffix)

    elif 'restore-marked-snapshots' in argsvars and argsvars['restore-marked-snapshots']:
        hbcmd.restore_marked_snapshots(namespace, marker, suffix)

    elif 'export-marked-snapshots' in argsvars and argsvars['export-marked-snapshots']:
        hbcmd.export_marked_snapshots(namespace, marker, suffix)

    elif 'delete-marked-snapshots' in argsvars and argsvars['delete-marked-snapshots']:
        hbcmd.delete_marked_snapshots(namespace, marker, suffix)

    else:
        print("WARNING: unknown sub-command args")


def handle_all_snapshots_command(argsvars):
    """
    Handles all CLI arguments for the **all-snapshots** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    if 'marker' in argsvars and argsvars['marker']:
        marker = argsvars['marker']

    if 'list-all-snapshots' in argsvars and argsvars['list-all-snapshots']:
        hbcmd.list_all_snapshots()

    elif 'list-all-marked-snapshots' in argsvars and argsvars['list-all-marked-snapshots']:
        hbcmd.list_all_marked_snapshots(marker)

    elif 'delete-all-snapshots' in argsvars and argsvars['delete-all-snapshots']:
        hbcmd.delete_all_snapshots()

    elif 'delete-all-marked-snapshots' in argsvars and argsvars['delete-all-marked-snapshots']:
        hbcmd.delete_all_marked_snapshots(marker)

    else:
        print("WARNING: unknown sub-command args")


def handle_clone_command(argsvars):
    """
    Handles all CLI arguments for the **clone** sub-command<br>
    :param argsvars: Dict of arguments<br>
    :return: None
    """
    hbcmd = HBaseCommander()

    source_namespace = None
    target_namespace = None
    marker = DEFAULT_MARKER
    suffix = DEFAULT_SUFFIX

    if 'source-namespace' in argsvars and argsvars['source-namespace']:
        source_namespace = argsvars['source-namespace']
    else:
        print("ERROR: must specify source namespace")
        return

    if 'target-namespace' in argsvars and argsvars['target-namespace']:
        target_namespace = argsvars['target-namespace']
    else:
        print("ERROR: must specify target namespace")
        return

    if 'marker' in argsvars and argsvars['marker']:
        marker = argsvars['marker']

    if 'suffix' in argsvars and argsvars['suffix']:
        suffix = argsvars['suffix']

    if ('clone-tables' in argsvars and argsvars['clone-tables'] and
            source_namespace and target_namespace):
        hbcmd.set_tables(source_namespace)
        if 'target-namespace' in argsvars:
            if 'target-namespace' == 'default':
                print("ERROR: unable to clone into default namespace")
            elif 'target-namespace' == 'hbase':
                print("ERROR: unable to clone into hbase namespace")
            else:
                print("calling hbcmd.clone_tables({}, {}, {})".format(source_namespace,
                                                                      target_namespace,
                                                                      marker, suffix))
                hbcmd.clone_tables(source_namespace, target_namespace,
                                   marker, suffix)
        else:
            print("ERROR: missing target namespace")

    else:
        print("WARNING: unknown sub-command args")


def main():
    """
    Main function: sets up the CLI argument parser<br>
    :return: None
    """
    # set global defaults
    today = date.today()
    DEFAULT_SUFFIX = today.strftime("%Y-%m-%d")

    # create the top-level parser
    parser = argparse.ArgumentParser(description='HBase Shell Commander')
    subparsers = parser.add_subparsers(help='sub-command help')

    # --------------------------------------------------------------------------
    # Command: namespace
    # --------------------------------------------------------------------------
    parser_namespace = subparsers.add_parser('namespace',
                                             description='Namespace Sub-Command',
                                             help='actions to list,create,drop namespaces')

    parser_namespace.add_argument('--list-namespaces', dest='list-namespaces',
                                  action='store_true',
                                  help='List All Table Namespaces')

    parser_namespace.add_argument('--check-namespace', dest='check-namespace',
                                  action='store', type=str,
                                  help='Check Table Namespace')

    parser_namespace.add_argument('--create-namespace', dest='create-namespace',
                                  action='store', type=str,
                                  help='Create Table Namespace')

    parser_namespace.add_argument('--drop-namespace', dest='drop-namespace',
                                  action='store', type=str,
                                  help='Drop Table Namespace')

    parser_namespace.set_defaults(func=handle_namespace_command)

    # --------------------------------------------------------------------------
    # Command: tables
    # --------------------------------------------------------------------------

    parser_tables = subparsers.add_parser('tables',
                                          description='Tables Sub-Command',
                                          help='actions for namespaced tables')

    parser_tables.add_argument('--namespace', dest='namespace',
                               action='store', default='default', type=str, required=True,
                               help='Specify Table Namespace (default: default)')

    parser_tables.add_argument('--list-tables', dest='list-tables',
                               action='store_true',
                               help='List All Tables in Namespace')

    parser_tables.add_argument('--describe-tables', dest='describe-tables',
                               action='store_true',
                               help='Describe All Tables in Namespace')

    parser_tables.add_argument('--count-tables', dest='count-tables',
                               action='store_true',
                               help='Count All Tables in Namespace')

    parser_tables.add_argument('--enable-tables', dest='enable-tables',
                               action='store_true',
                               help='Enable All Tables in Namespace')

    parser_tables.add_argument('--disable-tables', dest='disable-tables',
                               action='store_true',
                               help='Disable All Tables in Namespace')

    parser_tables.add_argument('--drop-tables', dest='drop-tables',
                               action='store_true',
                               help='Drop All Tables in Namespace')

    parser_tables.add_argument('--enable-table-replication', dest='enable-table-replication',
                               action='store_true',
                               help='Enable Replication for All Tables in Namespace')

    parser_tables.add_argument('--disable-table-replication', dest='disable-table-replication',
                               action='store_true',
                               help='Disable Replication for All Tables in Namespace')

    parser_tables.add_argument('--major-compact', dest='major-compact',
                               action='store_true',
                               help='Major Compaction for All Tables in Namespace')

    parser_tables.set_defaults(func=handle_tables_command)

    # --------------------------------------------------------------------------
    # Command: all-tables
    # --------------------------------------------------------------------------

    parser_all_tables = subparsers.add_parser('all-tables',
                                              description='All Tables Sub-Command',
                                              help='actions for all tables')

    parser_all_tables.add_argument('--list-all-tables', dest='list-all-tables',
                                   action='store_true',
                                   help='List All Tables in All Namespaces')

    parser_all_tables.add_argument('--describe-all-tables', dest='describe-all-tables',
                                   action='store_true',
                                   help='Describe All Tables in All Namespaces')

    parser_all_tables.add_argument('--count-all-tables', dest='count-all-tables',
                                   action='store_true',
                                   help='Count All Tables in All Namespaces')

    parser_all_tables.set_defaults(func=handle_all_tables_command)

    # --------------------------------------------------------------------------
    # Command: snapshots
    # --------------------------------------------------------------------------

    parser_snapshots = subparsers.add_parser('snapshots',
                                             description='Snapshots Sub-Command',
                                             help='actions for namespaced snapshots')

    parser_snapshots.add_argument('--namespace', dest='namespace',
                                  action='store', default='default', type=str, required=True,
                                  help='Specify Table Namespace (default: default)')

    parser_snapshots.add_argument('--snapshot-tables', dest='snapshot-tables',
                                  action='store_true',
                                  help='Snapshot All Tables in Namespace')

    parser_snapshots.add_argument('--list-marked-snapshots', dest='list-marked-snapshots',
                                  action='store_true',
                                  help='List Namespaced Snapshots Marked by hbcmd')

    parser_snapshots.add_argument('--restore-marked-snapshots', dest='restore-marked-snapshots',
                                  action='store_true',
                                  help='Restore Snapshots Marked by hbcmd')

    parser_snapshots.add_argument('--export-marked-snapshots', dest='export-marked-snapshots',
                                  action='store_true',
                                  help='Export Marked Snapshots to Remote Cluster')

    parser_snapshots.add_argument('--delete-marked-snapshots', dest='delete-marked-snapshots',
                                  action='store_true',
                                  help='Delete Namespaced Snapshots Marked by hbcmd (use --namespace)')

    parser_snapshots.add_argument('--marker', dest='marker',
                                  action='store', default=DEFAULT_MARKER, type=str,
                                  help="Snapshot Marker (default: {})".format(DEFAULT_MARKER))

    parser_snapshots.add_argument('--suffix', dest='suffix',
                                  action='store', default=DEFAULT_SUFFIX, type=str, required=True,
                                  help="Snapshot Suffix (example: {})".format(DEFAULT_SUFFIX))

    parser_snapshots.set_defaults(func=handle_snapshots_command)

    # --------------------------------------------------------------------------
    # Command: all-snapshots
    # --------------------------------------------------------------------------

    parser_all_snapshots = subparsers.add_parser('all-snapshots',
                                                 description='All Snapshots Sub-Command',
                                                 help='actions for all snapshots')

    parser_all_snapshots.add_argument('--list-all-snapshots', dest='list-all-snapshots',
                                      action='store_true',
                                      help='List All Snapshots')

    parser_all_snapshots.add_argument('--list-all-marked-snapshots', dest='list-all-marked-snapshots',
                                      action='store_true',
                                      help='List All Snapshots Marked by hbcmd')

    parser_all_snapshots.add_argument('--delete-all-snapshots', dest='delete-all-snapshots',
                                      action='store_true',
                                      help='Delete All Snapshots')

    parser_all_snapshots.add_argument('--delete-all-marked-snapshots', dest='delete-all-marked-snapshots',
                                      action='store_true',
                                      help='Delete All Snapshots Marked by hbcmd')

    parser_all_snapshots.add_argument('--marker', dest='marker',
                                      action='store', default=DEFAULT_MARKER, type=str,
                                      help="Snapshot Marker (default: {})".format(DEFAULT_MARKER))

    parser_all_snapshots.set_defaults(func=handle_all_snapshots_command)

    # --------------------------------------------------------------------------
    # Command: clone
    # --------------------------------------------------------------------------

    parser_clone = subparsers.add_parser('clone',
                                         description='Clone Sub-Command',
                                         help='actions to clone tables')

    parser_clone.add_argument('--clone-tables', dest='clone-tables',
                              action='store_true', required=True,
                              help='Snapshot and Clone Tables from Source to Destination Namespace')

    parser_clone.add_argument('--source-namespace', dest='source-namespace',
                              action='store', type=str, required=True,
                              help='Source Table Namespace')

    parser_clone.add_argument('--target-namespace', dest='target-namespace',
                              action='store', type=str, required=True,
                              help='Target Table Namespace')

    parser_clone.add_argument('--marker', dest='marker',
                              action='store', default=DEFAULT_MARKER, type=str,
                              help="Snapshot Marker (default: {})".format(DEFAULT_MARKER))

    parser_clone.add_argument('--suffix', dest='suffix',
                              action='store', default=DEFAULT_SUFFIX, type=str, required=True,
                              help="Snapshot Suffix (example: {})".format(DEFAULT_SUFFIX))

    parser_clone.set_defaults(func=handle_clone_command)

    # --------------------------------------------------------------------------
    # Call Command Handlers
    # --------------------------------------------------------------------------

    args = parser.parse_args()
    argsvars = vars(args)
    args.func(argsvars)


def full_help(parser):
    """
    Helper function to output all help pages for all sub-parsers<br>
    :param parser: ArgumentParser<br>
    :return: None
    """
    # print main help
    print(parser.format_help())

    # retrieve subparsers from parser
    subparsers_actions = [
        action for action in parser._actions
        if isinstance(action, argparse._SubParsersAction)]

    for subparsers_action in subparsers_actions:
        # get all subparsers and print help
        for command, subparser in subparsers_action.choices.items():
            print('---------------------------------------------')
            print("Command '{}'".format(command))
            print(subparser.format_help())


if __name__ == "__main__":
    main()
