#!/usr/bin/env bash

for i in "$@"
do
case $i in
    -k=*|--key=*)
    SENSU_API_KEY="${i#*=}"
    shift # past argument=value
    ;;
    -h=*|--host=*)
    MONITORING_HOST="${i#*=}"
    shift # past argument=value
    ;;
    -c=*|--client=*)
    CLIENT="${i#*=}"
    shift # past argument=value
    ;;
    -v=*|--verify=*)
    VERIFY="${i#*=}"
    shift # past argument=value
    ;;
    *)
            # unknown option
    ;;
esac
done

if [ "$CLIENT" != "" ]
then
  RESULT="`curl -i -s -o /dev/null -w "%{http_code}" http://admin:$SENSU_API_KEY@${MONITORING_HOST}:4567/clients/$CLIENT`"
  if [[ "$VERIFY" == 'true' ]] && [[ $RESULT -ne 200 ]]
  then
    echo "$KEY: $RESULT"
    exit 1
  else
    if [ "$VERIFY" == "" ]
    then
      echo "$CLIENT: $RESULT"
      exit 0
    fi
  fi
else
  for CLIENT in `salt-key -l acc`
  do
   RESULT="`curl -i -s -o /dev/null -w "%{http_code}" http://admin:$SENSU_API_KEY@${MONITORING_HOST}:4567/clients/$CLIENT`"
  if [[ "$VERIFY" == 'true' ]] && [[ $RESULT -ne 200 ]] && [[ "$CLIENT" != "Accepted" ]] && [[ "$CLIENT" != "Keys:" ]]
  then
    echo "$CLIENT"
  else
    if [ "$VERIFY" == "" ]
    then
      echo "$CLIENT: $RESULT"
    fi
  fi
  done
fi
exit 0
