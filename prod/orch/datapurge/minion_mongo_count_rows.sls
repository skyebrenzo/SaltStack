copy_mongo_count_script:
  file.managed:
    - name: "/data/bin/mongo_collections_count.js"
    - source: "salt://orch/datapurge/files/mongo_collections_count.js"

count_mongo_rows:
  cmd.run:
    - name: /opt/mongo/bin/mongo maestro --quiet --ssl --sslAllowInvalidCertificates /data/bin/mongo_collections_count.js
