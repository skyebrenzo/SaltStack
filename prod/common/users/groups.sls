{% from 'common/env_vars.sls' import env,sroles %}
{% from 'common/users/inc.sls' import devops_users,sbe_users,qa_users,vendors_users,
                                      gid_devops,gid_sbe,gid_sfe,gid_qa,gid_vendors,
                                      gid_services %}

{##############################################################################}
{# add groups #}
{##############################################################################}

common_users_group_devops:
  group.present:
    - name: devops
    - gid: {{ gid_devops }}

common_users_group_sbe:
  group.present:
    - name: sbe
    - gid: {{ gid_sbe }}

common_users_group_sfe:
  group.present:
    - name: sfe
    - gid: {{ gid_sfe }}

common_users_group_qa:
  group.present:
    - name: qa
    - gid: {{ gid_qa }}

common_users_group_vendors:
  group.present:
    - name: vendors
    - gid: {{ gid_vendors }}

common_users_group_services:
  group.present:
    - name: services
    - gid: {{ gid_services }}

