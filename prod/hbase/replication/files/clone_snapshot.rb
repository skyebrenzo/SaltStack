snapshot_name = ARGV[0]
table = ARGV[1]

admin = @shell.hbase_admin

puts "clone_snapshot #{snapshot_name} #{table}"
admin.clone_snapshot(snapshot_name, table)

exit

