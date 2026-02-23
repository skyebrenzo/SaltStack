################################################################################
# MongoDB Atlas Client Installation
#-------------------------------------------------------------------------------
# Install all necessary tools on one Minion that will be elected as a MongoDB
# Atlas client.
# The execution of shell scripts (for upgrade MongoDB related data) must use
# this Minion.
#
# The mongodb_atlas_client_minion variable is defined by the pillar
# configuration on the path /srv/pillar/<ENV>/mongodb_atlas/<POD>.sls (this
# pillar is managed by the Hercules tool on https://sre-jenkins-<env>.symphony.com/job/hercules)
#
# The Minion selected to be the mongodb_atlas_client_minion will have appended
# to its grains stype and sroles the value "mongodb_atlas_client". The new
# value added to the grains can make it easy to discover and select the correct
# Minion when necessary.

{% from 'common/env_vars.sls' import hostname %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongo_org_shell_version %}
{% from 'symphony/repos.sls' import services_repo %}

{% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}

stype:
  grains.append:
    - value: mongodb_atlas_client

sroles:
  grains.append:
    - value: mongodb_atlas_client

{% set utils_dir = '/data/utils' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

mongodb_atlas_group:
  group.present:
    - name: {{ group  }}

mongodb_atlas_user:
  user.present:
    - name: {{ user }}
    - groups:
        - {{ group }}

{# Need to remove installed mongo to avoid conflict with symlink that we for the new mongo shell to keep backward compatibility on scripts #}
mongo_uninstall:
  pkg.removed:
    - name: mongo

mongodb_atlas_make_cache:
  cmd.run:
    - name: yum makecache

mongodb_atlas_install_client:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - mongodb-org-shell: {{ mongo_org_shell_version }}

{# creates symlink in /opt/mongo/bin/mongo to keep compatibility with scripts #}
create_symlink:
  file.symlink:
    - name: /opt/mongo/bin/mongo
    - target: /usr/bin/mongo
    - makedirs: True
    - mode: 751

{# Make sure run_mongo_hostfix.sh is installed. It is used in the rollback procedure. #}
mongodb_atlas_install_release_run_mongo_hotfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

{% endif %}
