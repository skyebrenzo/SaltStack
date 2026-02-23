admin = @shell.hbase_admin
admin.list('.*').each do |table|
  puts table
end

exit
