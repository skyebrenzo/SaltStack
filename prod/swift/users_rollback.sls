{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}

{% set disable_user_state_update = 'disableSwiftSearchForAllUsersByUserSwitch-SEARCH-1902.js' %}
{% set disable_swift_state = 'disableSwiftSearchUserEntitlement-SEARCH-1902.js' %}
{% set user_state = 'users_count.js' %}
{% set utils_dir = '/data/utils' %}
{% set swift_dir = '/data/utils/sbin/SwiftSearch' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}



{% if stype == 'mongo' or 'mongo' in stype %}

swift_global_update_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ swift_dir }}/{{ disable_swift_state }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

swift_users_count_script:
  file.managed:
    - name: {{ swift_dir }}/{{ user_state }}
    - source: salt://swift/files/user_count
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - showdiff: False

swift_users_update_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ swift_dir }}/{{ disable_user_state_update }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

swift_users_count_check_script:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ swift_dir }}/{{ user_state }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]


{% endif %}


