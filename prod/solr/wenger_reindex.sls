{% from 'common/env_vars.sls' import stype %}

{% if stype == 'solr_daddy' or 'solr_daddy' in stype %}
solr_ppl_reindex:
    cmd.run:
      - name: >-
          "/data/utils/sbin/wenger.sh index-rebuilder people > /data/utils/logs/people_reindexing.log 2>&1"

solr_ppl_sleeper:
    module.run:
      - test.sleep:
        - length: 300

solr_room_reindex:
    cmd.run:
      - name: >-
          "/data/utils/sbin/wenger.sh index-rebuilder room > /data/utils/logs/room_reindexing.log 2>&1 "

solr_room_sleeper:
    module.run:
      - test.sleep:
        - length: 301

solr_msg_reindex:
    cmd.run:
      - name: >-
          "/data/utils/sbin/solr_socialmessage_index.sh > /data/utils/logs/social_reindexing.log 2>&1 &"
      - onlyif:
          - 'if [[ $(ps -ef | grep wenger | grep index | grep -v grep | grep -c room) == 0 ]]; then exit 0; else echo "rooms still running, wait and run socialmessage exclusively"; exit 1; fi'
{% endif %}
