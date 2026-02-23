snapshot_suffix = "{{ snapshot_suffix }}"
hbase_shell = "{{ hbase_shell }}"
hbase_bin_dir = "{{hbase_bin_dir }}"

admin = @shell.hbase_admin

snapshots = admin.list_snapshot(".*-#{snapshot_suffix}")
tables = admin.list

snapshots.each do |snapshot|
    if not tables.include? snapshot.table
        puts "#{hbase_shell} #{hbase_bin_dir}/clone_snapshots.py #{snapshot.getName} #{snapshot.table}"
    end
end

exit

