admin = @shell.hbase_admin

admin.list('.*').each do |table|
  column_families = admin.get_column_families(table)
  column_families.each do |column_family|
    column = eval(column_family.to_s)
    if column['REPLICATION_SCOPE'] == '0'
      puts "alter #{table}, { NAME => #{column['NAME']}, REPLICATION_SCOPE => '1' }"
      alter table, { NAME => column['NAME'], REPLICATION_SCOPE => '1' }
    end
  end
end

exit
