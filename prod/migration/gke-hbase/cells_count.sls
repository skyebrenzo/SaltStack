{% from 'common/env_vars.sls' import pod_eid,client_short,domain,pod_defaults %}
{% from 'hadoop/inc.sls' import hadoop_user,hadoop_group,
                                hbase_user,hbase_group,
                                hadoop_install_dir,hbase_install_dir,
                                hadoop_data_dir,hbase_data_dir,
                                hadoop_home_dir,hbase_home_dir,
                                ha_namenode
                                %}
{% set repo_user = salt['pillar.get'](pod_defaults + ':datadog:artifactory_user', '') %}
{% set repo_pwd = salt['pillar.get'](pod_defaults + ':datadog:artifactory_pswd', '') %}
{% set repo_base_url = 'https://' + repo_user + ':' + repo_pwd + '@' + 'repo.symphony.com' %}

{% set default_hmaster = client_short + '-hbase-master' %}
{% set hmaster = salt['grains.get']('hmaster', default_hmaster) + '.' + domain %}
{% if ha_namenode %}
  {% set hdfs_url = 'hdfs://' + client_short %}
{% else %}
  {% set hdfs_url = 'hdfs://' + hmaster + ':9000' %}
{% endif %}

soft_dependencies:
  pkg.installed:
    - pkgs:
      - parallel
  file.managed:
    - name: /opt/hbase/lib/symphony-mapred-hbase-shaded.jar
    - source: {{ repo_base_url }}/artifactory/libs-release-local/com/symphony/datastore/symphony-mapred-hbase/main-23/symphony-mapred-hbase-main-23-shaded.jar
    - skip_verify: True
    - makedirs: True
    - user: hbase
    - group: hbase
    - mode: '0644'
    - require_in:
      - cmd: hbase_copy_job_to_dfs

enforce_mapred_dir_mode:
  file.directory:
    - name:  /data/hadoop/tmp/mapred
    - user: hbase
    - group: hbase
    - dir_mode: 770
    - file_mode: 770
    - makedirs: True
    - recurse:
      - user
      - group
      - mode

hadoop_job_folder_dfs:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -mkdir /rowcellcount
    - unless: {{ hadoop_install_dir }}/bin/hdfs dfs -ls /rowcellcount
    - runas: {{ hadoop_user }}

hadoop_job_folder_dfs_to_hbase:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -chown hbase /rowcellcount
    - require:
      - cmd: hadoop_job_folder_dfs
    - runas: {{ hadoop_user }}


hbase_copy_job_to_dfs:
  cmd.run:
    - name: {{ hadoop_install_dir }}/bin/hdfs dfs -copyFromLocal /opt/hbase/lib/symphony-mapred-hbase-shaded.jar /opt/hbase/lib/symphony-mapred-hbase-shaded.jar
    - require:
      - cmd: hadoop_job_folder_dfs_to_hbase
    - unless:
      - {{ hadoop_install_dir }}/bin/hdfs dfs -stat  /opt/hbase/lib/symphony-mapred-hbase-shaded.jar
    - runas: {{ hbase_user }}


copy_hbase_cell_script:
  file.managed:
    - name : '/tmp/cells-count.sh'
    - user: root
    - group: root
    - mode: 755
    - source: salt://migration/gke-hbase/files/cells-count.sh
    - template: jinja
    - defaults:
        pod_eid: {{ pod_eid }}
        hdfs_url: {{ hdfs_url }}
    - require_in:
      - cmd: run_the_count

run_the_count:
  cmd.run:
    - name: /tmp/cells-count.sh
    - require:
      - cmd: hbase_copy_job_to_dfs
      - file: copy_hbase_cell_script
    - runas: {{ hbase_user }}

# this will collect the result on salt master at
#  /var/cache/salt/master/minions/<MINION>/files/tmp/cells-count-tenant-{{ pod_eid }}.log
count_collect_salt-master:
  module.run:
    - name: cp.push
    - path: /tmp/cells-count-tenant-{{ pod_eid }}.log
    - require:
      - cmd: run_the_count
