#!/usr/bin/env bash

tables=$( {{ hbase_shell }} {{ list_tables }} )
max_jobs={{ max_jobs }}
peer_zk_quorum='{{ peer_zk_quorum }}'
copy_table="{{ hbase_install_dir }}/bin/hbase org.apache.hadoop.hbase.mapreduce.CopyTable"

hbase_scanner_cache_size={{ hbase_scanner_cache_size }}
copy_table_options="-Dhbase.client.scanner.caching=${hbase_scanner_cache_size}"
copy_table_options="$copy_table_options -Dmapred.map.tasks.speculative.execution=false"



# limit number of parallel background jobs
function pwait() {
  while [ $(jobs -p | wc -l) -ge $1 ]; do
    sleep 2
  done
}


for t in $tables
do
    echo "----------- $t ---------------"
    date
    $copy_table $copy_table_options --peer.adr=$peer_zk_quorum $t &
    date
    pwait $max_jobs
done
