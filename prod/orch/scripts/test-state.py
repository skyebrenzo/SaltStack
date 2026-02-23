#!/usr/bin/env python3

import yaml
import sys
import logging
import os
from jinja2 import Environment, FileSystemLoader

__project__ = os.path.basename(os.path.dirname(__file__))
__localrepo__ = os.path.dirname(os.path.dirname(__file__))
__templates__ = os.path.join(__localrepo__, 'states')

__format__ = '%(levelname)s:PID%(process)d:%(name)s:%(filename)s:line %(lineno)d:%(funcName)s:%(message)s'  # w/o time
__formatter__ = logging.Formatter(__format__)
__console__ = logging.StreamHandler()
__console__.setFormatter(__formatter__)

LOG = logging.getLogger(__project__)
LOG.handlers = []
LOG.addHandler(__console__)
LOG.setLevel(10)

if __name__ == "__main__":
    env = Environment(autoescape=False,
                      trim_blocks=True,
                      keep_trailing_newline=True,
                      loader=FileSystemLoader(__templates__))

    try:
        # Read command line options, select first one - expecting a file name in dir ../states
        salt_state_file_name = sys.argv[1]
        # Can we create a Jinja2 template from the file?
        template = env.get_template(salt_state_file_name)
        # Can we render a Jinja2 template from the file?
        salt_state_rendered = template.render()
        # Log rendered Jinja2 template for review; requires LOG.setLevel(10)
        LOG.debug(' rendered:\n{}'.format(salt_state_rendered))
        # Can we deserialize the Jinja2 template as YAML?
        salt_state_deserialized = yaml.load(salt_state_rendered, Loader=yaml.SafeLoader)
        # Log logically equivalent YAML for review; requires LOG.setLevel(10)
        LOG.debug(' (de/re)serialized:\n{}'.format(yaml.dump(salt_state_deserialized, default_flow_style=False)))
    except Exception as err:
        LOG.error(err)

    pass  # set breakpoint for debugger here
