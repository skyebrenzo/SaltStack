# ===========================================================================================
# Purpose:
# truncate session and session-user-index tables in hbase
#
# sudo salt state.sls utility.entity_transformation.transform_hbase saltenv=[dev |qa |uat |stage |prod]
# ===========================================================================================

{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_user     = 'hbase' %}
{% set hbase_group    = 'hbase' %}
{% set hbase_exe      = '/opt/hbase/bin/hbase' %}

transform_hbase_wipe_session_user_index:
  cmd.run:
    - name: echo 'truncate "symphony-session-user-index";' | {{ hbase_exe }} shell --noninteractive
    - runas: {{ hbase_user }}


transform_hbase_wipe_sessions:
  cmd.run:
    - name: echo 'truncate "symphony-session";' | {{ hbase_exe }} shell --noninteractive
    - runas: {{ hbase_user }}