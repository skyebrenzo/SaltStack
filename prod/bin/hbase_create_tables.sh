# To run script:
# scripts/tables-create.sh | bin/hbase shell
# Tables with the "lc-" prefix are the ones that do not require transformation when we switched to numeric user ID

# m: family for message
# r: family for delivery receipt
# t: family for to/recipients
# e: family for read receipt
echo "create 'symphony-message'  , {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}, {NAME => 'r', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 'e', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 't', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 'a', COMPRESSION => 'SNAPPY', VERSIONS => 1}"
echo "disable 'symphony-message'"
echo "alter 'symphony-message', {NAME => 'r', VERSIONS => 1}"
echo "alter 'symphony-message', {NAME => 't', VERSIONS => 1}"
echo "enable 'symphony-message'"

echo "create 'symphony-message-hsm-failed'  , {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}, {NAME => 'r', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 'e', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 't', COMPRESSION => 'SNAPPY', VERSION => 1}, {NAME => 'a', COMPRESSION => 'SNAPPY', VERSIONS => 1}"
echo "disable 'symphony-message-hsm-failed'"
echo "alter 'symphony-message-hsm-failed', {NAME => 'r', VERSIONS => 1}"
echo "alter 'symphony-message-hsm-failed', {NAME => 't', VERSIONS => 1}"
echo "enable 'symphony-message-hsm-failed'"


# statistics gathering
echo "create 'symphony-stat'  , {NAME => 's', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# not in used at the moment
echo "create 'symphony-notification'  , {NAME => 'r', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# index for private rooms / ims
echo "create 'symphony-userthreadindex'  , {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# Retention index table
echo "create 'symphony-retention', {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# keep track of user's blast message
echo "create 'symphony-blast'  , {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# External message table
echo "create 'symphony-external-msg', {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}, {NAME => 'bm', COMPRESSION => 'SNAPPY', VERSIONS => 1}, {NAME => 't', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# trending table
echo "create 'lc-trending', {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"
echo "create 'lc-trendRanking', {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# thread index to group all messages in threads 
echo "create 'lc-threadindex-v2'  , {NAME => 'l', COMPRESSION => 'SNAPPY', VERSIONS => 1}, {NAME => 'f', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# Unread timestamp table
echo "create 'symphony-last-read', {NAME => 'u', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

# user relation weights table. each event will be deleted bu HBase after 15552000 seconds (180 days) automatically
echo "create 'symphony-relations', {NAME => 'r', COMPRESSION => 'SNAPPY', VERSIONS => 1, TTL => 15552000}"

# presence table
echo "create 'symphony-presence', {NAME => 'r', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

#keywordstaging for a keyword typeahead feature
echo "create 'symphony-keywordstaging', {NAME => 'm', COMPRESSION => 'SNAPPY', TTL=>'7884000', VERSIONS => 1}"

#attachments by thread feature
echo "create 'symphony-attachments', {NAME => 'm', COMPRESSION => 'SNAPPY', VERSIONS => 1}"

#keystore
echo "create 'symphony-keystore-wrappedaccountkeys', {NAME => 'a', COMPRESSION => 'NONE', VERSIONS => 1}"
echo "create 'symphony-keystore-clientcerts', {NAME => 'c', COMPRESSION => 'NONE', VERSIONS => 1}"
echo "create 'symphony-keystore-wrappedcontentkeys', {NAME => 'k', COMPRESSION => 'NONE', VERSIONS => 1}"


# this can't be run in the shell.  Create symphony-notification table with 10 presplits
# ./hbase org.apache.hadoop.hbase.util.RegionSplitter symphony-notification UniformSplit -c 10 -f r
# log back into shell
# disable 'symphony-notification'
# alter 'symphony-notification', {NAME => 'r', COMPRESSION => 'SNAPPY', VERSIONS => 1}
# enable 'symphony-notification'
