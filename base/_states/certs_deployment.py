from __future__ import absolute_import, print_function, with_statement
import logging
log = logging.getLogger(__name__)


def verify(name):
    return __salt__['certs_deployment.verify'](name)
