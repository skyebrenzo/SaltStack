# -*- coding: utf-8 -*-
"""
This file contains module which verify deployed certificate.
"""
from __future__ import absolute_import, print_function, unicode_literals

import jks
import xml.etree.ElementTree as ET
import os
import traceback
import pprint


def _get_keystore_info_from_server_xml(path):
    keystore = ""
    passphrase = ""
    tree = ET.parse(path)
    root = tree.getroot()
    connector = root.findall("./Service[@name='CatalinaBot']/Connector")
    if connector:
        keystore = connector[0].get("keystoreFile")
        passphrase = connector[0].get("keystorePass")
    return keystore, passphrase


def verify(name):
    """
      Verify keystore that deployed into server.xml.
    """
    ret = {"name": name, "changes": {}, "result": True, "comment": ""}
    if not os.path.exists(name):
        ret["comment"] = "Could not found {}. Skip validation".format(name)
        return ret
    keystore, passphrase = _get_keystore_info_from_server_xml(name)
    try:
        load = jks.KeyStore.load(keystore, passphrase)
        comment = "Path {} contains correct passphrase for keystore".format(
            name)
        stacktrace = None
    except Exception as e:
        stacktrace = traceback.format_exc()
        ret["result"] = False
        comment = '\n\n' + str(e.args)
    comment_formatted = pprint.pformat(comment, indent=2)
    if stacktrace is not None:
        comment_formatted += '\n\n' + stacktrace
    ret["comment"] = comment_formatted
    return ret
