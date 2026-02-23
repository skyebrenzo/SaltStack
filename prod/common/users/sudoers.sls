{% from 'common/env_vars.sls' import env,sroles %}
{% from 'common/users/inc.sls' import devops_users,sbe_users,qa_users,
                                      gid_devops,gid_sbe,gid_sfe,gid_qa,gid_services %}

{##############################################################################}
{# add devops to sudoers #}
{##############################################################################}

#common_users_sudoers:
#  file.blockreplace:
#    - name: /etc/sudoers
#    - marker_start: "# START managed zone devops -DO-NOT-EDIT-"
#    - marker_end: "# END managed zone devops --"
#    - append_if_not_found: True
#    - content: |
#        # Allows people in group devops to run all commands
#        %devops ALL=(ALL) NOPASSWD:ALL
#
#common_users_sudoers:
#  file.append:
#    - name: /etc/sudoers
#    - text: 
#      - "# Allows people in group devops to run all commands"
#      - "%devops ALL=(ALL) NOPASSWD:ALL"

common_users_devops_sudoers:
  file.managed:
    - name: /etc/sudoers.d/devops-users
    - contents: |
        # User rules for devops group
        %devops ALL=(ALL) NOPASSWD:ALL
    - user: root
    - group: root
    - mode: 440

{% if env == 'dev' or env == 'qa' %}
common_users_qa_sudoers:
  file.managed:
    - name: /etc/sudoers.d/qa-users
    - contents: |
        # User rules for qa group
        %qa ALL=(ALL) NOPASSWD:ALL
    - user: root
    - group: root
    - mode: 440

common_users_sbe_sudoers:
  file.managed:
    - name: /etc/sudoers.d/sbe-users
    - contents: |
        # User rules for sbe group
        %sbe ALL=(ALL) NOPASSWD:ALL
    - user: root
    - group: root
    - mode: 440

common_users_sfe_sudoers:
  file.managed:
    - name: /etc/sudoers.d/sfe-users
    - contents: |
        # User rules for sfe group
        %sfe ALL=(ALL) NOPASSWD:ALL
    - user: root
    - group: root
    - mode: 440

common_users_vendors_sudoers:
  file.managed:
    - name: /etc/sudoers.d/vendors-users
    - contents: |
        # User rules for vendors group
        %vendors ALL=(ALL) NOPASSWD:ALL
    - user: root
    - group: root
    - mode: 440
{% endif %}

