#!/usr/bin/env hbase-jruby
admin = @shell.hbase_admin

copy_tables_list = String.new("/opt/hbase/bin/copy_tables_list.txt")

file_export = File.open("#{copy_tables_list}", 'w')

admin.list('.*').each do |table|
    begin
        # For each table, generate copy table command.
        file_export.write("/opt/hbase/bin/hbase org.apache.hadoop.hbase.mapreduce.CopyTable -Dhbase.mapreduce.scan.cachedrows={{ hbase_scan_cached_rows }}  --peer.adr={{ hbase_replication_peer_zk_quorum }} #{table} | tee /tmp/copy_#{table}.out\n")
        
    rescue => ex
      $stderr.puts "Failed to generate list of Tables to Copy: #{ex}"
      return
    end
end

puts "Generated Snapshot export commands under - #{copy_tables_list}";

exit