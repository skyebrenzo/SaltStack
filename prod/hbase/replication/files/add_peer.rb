id = ARGV[0]
zk_quorum = ARGV[1]
tableCFs = nil

replication_admin = @shell.hbase_replication_admin
peers = replication_admin.list_peers


if peers.key?(id)
  if peers[id] == zk_quorum
    puts"No Change: #{id} #{zk_quorum}"
  else
    puts"Update: #{id} #{zk_quorum}"
    replication_admin.remove_peer(id)
    replication_admin.add_peer(id, zk_quorum, tableCFs)
  end
else
  puts "Add: #{id}, #{zk_quorum}, #{tableCFs}"
  replication_admin.add_peer(id, zk_quorum, tableCFs)
end

puts "List:"
peers = replication_admin.list_peers
peers.entrySet().each do |e|
  state = replication_admin.get_peer_state(e.key)
  tableCFs = replication_admin.show_peer_tableCFs(e.key)
  puts "#{e.key} #{e.value} #{state} #{tableCFs}"
end

exit
