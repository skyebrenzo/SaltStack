snapshot_suffix = ARGV[0]

admin = @shell.hbase_admin

snapshots = admin.list_snapshot(".*-#{snapshot_suffix}")

snapshots.each do |s|
  puts "Removing #{s.getName}"
  admin.delete_snapshot(s.getName)
end

return
