# This is the ES Dashboard Docker machine building formula.
#
# Usage:
# salt '<target_minion_name>' state.apply esd_build saltenv=<env> \
# pillar='{"key_1":"<VALUE_1>", "key_2":"<VALUE_2>"}'
#
# pillars/params:
# all variables defined in files/vars.jinja are mandatory.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >

include:
  - esd.docker_setup.engine.install
  - esd.docker_setup.compose.install