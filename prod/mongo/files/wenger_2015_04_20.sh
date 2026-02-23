#!/bin/bash

# pulled from https://github.com/SymphonyOSF/SBE/blob/dev/symphony-utility/src/main/scripts/wenger.sh
# commit 44beabf1ca0

# uncomment the following if  want to use jvm param
if [ -z "$ZKADDRESS" ]; then
    ZKADDRESS="${ENV}-zookeeper1.symphony.com:2181"
fi

if [ -z "$KEYSTORE" ]; then
KEYSTORE="/data/certs/tomcat/tomcat.keystore"
fi

if [ -z "$TRUSTSTORE" ]; then
TRUSTSTORE="/data/certs/tomcat/tomcat.keystore"
fi

KEYSTORE_PASS="Grea8Day4Symphony!"
TRUSTSTORE_PASS="Grea8Day4Symphony!"
KAFKA_PROPERTIES="conf/client.security.properties"
CRYPTOLIBPATH="/data/apps/retention/cryptolib/"


ARGS=$@
echo "ARGS: $ARGS"

ROOTDIR=$(dirname $0)/..
BINDIR="${ROOTDIR}/bin"
LIBDIR="${ROOTDIR}/lib"
CONFDIR="${ROOTDIR}/conf"
LOGDIR="${ROOTDIR}/logs"

VMARGS="-Dlivecurrent.env=$ENV -Djavax.security.auth.useSubjectCredsOnly=false -Djava.io.tmpdir=/tmp -Dlog.dir=$LOGDIR -DZKAddress=$ZKADDRESS -Djavax.net.ssl.trustStore=$TRUSTSTORE -Djavax.net.ssl.keyStore=$KEYSTORE -Djavax.net.ssl.keyStorePassword=$KEYSTORE_PASS -Djavax.net.ssl.trustStorePassword=$TRUSTSTORE_PASS -Dkafka.client.security.properties=$KAFKA_PROPERTIES -Djava.library.path=$CRYPTOLIBPATH"

exec $JAVA_HOME/bin/java $VMARGS -jar $BINDIR/wenger.jar $ARGS