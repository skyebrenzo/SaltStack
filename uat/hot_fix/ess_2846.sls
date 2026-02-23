
ESS-2861_mongo_hotfix_file:
  file.managed:
    - name: /data/utils/ess_2861.js
    - source: salt://hot_fix/ES-761/ess_2861.js
    - user: root
    - group: root
    - mode: 664

