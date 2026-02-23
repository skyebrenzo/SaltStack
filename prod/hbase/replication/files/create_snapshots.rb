snapshot_suffix = ARGV[0]

admin = @shell.hbase_admin

snapshots = admin.list_snapshot(".*-#{snapshot_suffix}")

admin.list('.*').each do |table|
  snapshot_name = "#{table}-#{snapshot_suffix}"
  if snapshots.any? {|s| s.name == snapshot_name }
    puts "#{snapshot_name} exists"
  else
    puts "Creating #{snapshot_name}"
    admin.snapshot(table, snapshot_name)
  end
end

return
