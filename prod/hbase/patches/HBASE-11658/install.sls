{% from 'hadoop/inc.sls' import   hbase_user,hbase_group,hbase_install_dir %}

hbase_patches_HBASE_11658_install_hirb_rb:
  file.managed:
    - name: {{ hbase_install_dir }}/bin/hirb.rb
    - source: salt://hbase/patches/HBASE-11658/new/hirb.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755


hbase_patches_HBASE_11658_install_commands_rb:
  file.managed:
    - name: {{ hbase_install_dir }}/lib/ruby/shell/commands.rb
    - source: salt://hbase/patches/HBASE-11658/new/commands.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 644


hbase_patches_HBASE_11658_install_shell_rb:
  file.managed:
    - name: {{ hbase_install_dir }}/lib/ruby/shell.rb
    - source: salt://hbase/patches/HBASE-11658/new/shell.rb
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 644


