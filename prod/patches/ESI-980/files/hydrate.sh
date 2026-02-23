rm -rf msg-info local-msg-dirty local-msg-clean local-msg-info-$HOST wenger-log raw-msgs-$HOST


export HOST=`hostname`

echo WENGER
(cd /data/utils/sbin ; bash wenger.sh messages_logger -source MESSAGE -start 2017-12-01-00-00-00 -end 2017-12-12-00-00-00) > wenger-log

cd /data/xpod/tools

echo LOG
sudo /bin/cp /data/utils/logs/symphony.log .
chown xpod:xpod symphony.log

echo LOCAL UNIV
grep -Ff to-hydrate-$HOST symphony.log > local-msg-dirty

echo LOCAL INFO
cat local-msg-dirty | sed -e 's/^.*Wenger. (main) //' | sed -e 's/,.*$//' > local-msg-clean
grep -Ff local-msg-clean symphony.log | sed -e 's/^.*Wenger. (main) //' | grep -v 2017-12 | sort | uniq > local-msg-info-$HOST

echo MSGS
for i in `cat local-msg-clean` ; do
  bash msg.sh $i localhost >> raw-msgs-$HOST
  echo -n '' >> raw-msgs-$HOST
done


