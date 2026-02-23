#!/usr/bin/env hbase-jruby
admin = @shell.hbase_admin

verify_replication_list = String.new("/opt/hbase/bin/verify_replication_list.txt")

file_export = File.open("#{verify_replication_list}", 'w')

admin.list('.*').each do |table|
    begin
        # For each table, verify replication.
        file_export.write("/opt/hbase/bin/hbase org.apache.hadoop.hbase.mapreduce.replication.VerifyReplication -Dhbase.mapreduce.scan.cachedrows={{ hbase_scan_cached_rows }} {{ hbase_replication_peer_id }} #{table} | tee  /tmp/verify_replication_#{table}.out\n")
        
    rescue => ex
      $stderr.puts "Failed to generate list of Tables to verify: #{ex}"
      return
    end
end

puts "Generated Snapshot export commands under - #{verify_replication_list}";

exit