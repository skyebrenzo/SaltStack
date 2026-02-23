#!/bin/bash

CMD='cat'
FILE=$1

if [ "$FILE" == '-z' ]
then
  CMD='zcat'
  FILE=$2
fi

$CMD $FILE | awk '/Unexpected exception when closing context for request null/{skip=11;next} skip>0{--skip;next} {print}' |

grep -v 'com.symphony.remoteservice.longpoll.server.ReverseLongPollServiceReceiver' |

awk '/com.symphony.keymanager.services.KeyRotationService/{skip=11;next} skip>0{--skip;next} {print}' |

awk '/Unhandled message type: READRECEIPT/{skip=1;next} skip>0{--skip;next} {print}' | 

awk '/Unhandled message type: DOWNLOAD_EVENT/{skip=1;next} skip>0{--skip;next} {print}'

