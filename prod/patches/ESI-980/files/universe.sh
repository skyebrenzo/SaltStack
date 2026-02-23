if [ ! -e parse.pl ] ; then
  echo "Must have a parse.pl"
  exit -1
fi

if [ ! -e msg.sh ] ; then
  echo "Must have a msg.sh"
  exit -2
fi

export HOST=`hostname`

echo CLEAN
rm -rf msgids uniq-msgids messages-already-here found-message-ids to-hydrate-$HOST
echo PARSE
zcat /data/xpod/symphony.log.2017-12-* | perl parse.pl  > msgids
echo UNIQ
cat msgids | sed -e 's/\..*$//' | sort | uniq -u > uniq-msgids
echo "ALREADY HERE"
for i in `cat uniq-msgids` ; do bash msg.sh $i localhost; done >> messages-already-here 2>&1
echo FOUND
grep messageId messages-already-here | sed -e 's/^.*messageId.":\\"//' |  sed -e 's/\\//g' | sed -e 's/".*$//' > found-message-ids
echo TODO
grep -v -Ff found-message-ids uniq-msgids > to-hydrate-$HOST
