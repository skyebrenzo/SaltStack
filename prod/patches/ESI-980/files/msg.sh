#
# Key ids
#

export MESSAGE_ID=$1
export HOST=$2

if [ "$MESSAGE_ID" == "" ] ; then
  echo "$0 MESSAGE_ID HOST"
  exit 1
fi
if [ "$HOST" == "" ] ; then
  echo "$0 MESSAGE_ID HOST"
  exit 1
fi


curl -X POST -d "{ \"type\":\"EXEC\",\"mbean\":\"com.symphony.jmx:name=MessageQuery\",\"operation\":\"getMessage\",\"arguments\":[\"${MESSAGE_ID}\"]}" ${HOST}:11502/xpod-client/

echo ""
