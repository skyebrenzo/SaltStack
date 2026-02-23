#!/bin/ksh
# Simple script to install Solr instance
# Script will check if the solr tomcat instance is installed - this script needs to be run after the tomcat installation
#
# Copy following files from commons/src/main/resources to the $installDir before run this script
#
# solr-4.10.2.tar
# solr.room.schema.xml
# solr.socialmessage.schema.xml
# solr.directory.schema.xml
# solrconfig.xml
# twittertypes.txt
# apache-log4j-extras-1.1.jar
# solr.log4j.xml
# solr.context.xml
# clusterprops.json
#
#
# NOTE: after this installation script, bring up solr tomcat instance, then run following command to create "socialmessages" collection in solr
#
# GS Original
# curl 'http://d131843-001.dc.gs.com:8880/solr/admin/collections?action=CREATE&name=socialmessages&numShards=2&replicationFactor=2'
#
# Symphony Demo
# curl 'https://SOLR_HOST:8883/solr/admin/collections?action=CREATE&name=socialmessage&numShards=2&replicationFactor=2'
# curl 'https://SOLR_HOST:8883/solr/admin/collections?action=CREATE&name=room&numShards=1&replicationFactor=4'
# curl 'https://SOLR_HOST:8883/solr/admin/collections?action=CREATE&name=directory&numShards=1&replicationFactor=4'
#
#
if (( ${#} < 4 )) ; then
   echo "Usage: installSolrInstance.sh <comma separated zkhost and port for Zookeeper instances> <namespace> <yes or no - yes to recreate solr home, NOTE: solr data will be cleaned out if you choose "yes"> <host_address> <shard_name>"
   exit
fi
JAVA_HOME=/usr/java/latest
SOLR_VERSION=4.10.2
BASE=/data

installDir=$BASE/external-software
echo "installDir=$BASE/external-software"

solrHome=solr
echo "solrHome=$solrHome"

app=solr
echo "app=$app"

tomcatBase=tomcat
echo "tomcatBase=tomcat"

collectionSocialMessage=socialmessage
echo "collectionSocialMessage=socialmessage"

# collectionPeople=people
# echo "collectionPeople=people"

collectionDirectory=directory
echo "collectionDirectory=directory"

collectionRoom=room
echo "collectionRoom=room"

if [ ! -d "$BASE/$tomcatBase/$app-tomcat" ]; then
   echo "Error: installSolrInstance.sh requires tomcat instance $app installed: $BASE/$tomcatBase/$app-tomcat "
   exit
fi

#solrHttpPort=8880
solrHttpPort=8883
echo "solrHttpPort=$solrHttpPort"

zkClientTimeout=20000
echo "zkClientTimeout=$zkClientTimeout"

zkHost=$1
echo "zkHost=$zkHost"

ns=$2
echo "ns=$ns"

recreate=$3
echo "recreate=$recreate"

hostSolr=$4
echo "hostSolr=$hostSolr"

#shard=shard1
#if (( ${#} > 4 )) ; then
#  shard=$5
#fi

echo "Home:$BASE"
if [[ -d "$BASE/$solrHome" && $recreate != "yes" ]];then
   echo "$BASE/$solrHome already exist, but you choose not to recreate solr home"
   echo "Solr Home $BASE/$solrHome will not be re-created. "
fi
if [ $recreate = "yes" ]; then
   cp -rf $BASE/$solrHome $BASE/$solrHome.SAVE
   rm -rf $BASE/$solrHome
fi
echo "Installing Solr"
echo "Creating $BASE/solr-${SOLR_VERSION} if it doesn't exist"
if [ ! -d "$BASE/solr-${SOLR_VERSION}" ]; then
   cp ${installDir}/solr-${SOLR_VERSION}.tar $BASE
   cd $BASE
   tar -xvf solr-${SOLR_VERSION}.tar
   mkdir $BASE/solr-${SOLR_VERSION}/example/solr-webapp/webapp
   cp $BASE/solr-${SOLR_VERSION}/dist/solr-${SOLR_VERSION}.war $BASE/solr-${SOLR_VERSION}/example/solr-webapp/webapp
   cd $BASE/solr-${SOLR_VERSION}/example/solr-webapp/webapp
   $JAVA_HOME/bin/jar xvf solr-${SOLR_VERSION}.war
   rm $BASE/solr-${SOLR_VERSION}.tar
fi
echo "Adding ZKHost to tomcat $app instance CATALINA_OPTS: $BASE/$tomcatBase/$app-tomcat/bin/setenv.sh"
sed -i "s/export CATALINA_OPTS='/export CATALINA_OPTS='\-DzkHost=$zkHost\/$ns\ /g" $BASE/$tomcatBase/$app-tomcat/bin/setenv.sh
if [ ! -d "$BASE/$solrHome" ]; then
   mkdir $BASE/$solrHome
   cp -rf $BASE/solr-${SOLR_VERSION}/example/solr/* $BASE/$solrHome
   cp $BASE/solr-${SOLR_VERSION}/dist/solr-${SOLR_VERSION}.war $BASE/$solrHome
   rm -rf $BASE/$solrHome/zoo.cfg
   rm -rf $BASE/$solrHome/README.txt
   rm -rf $BASE/$solrHome/bin
   mv $BASE/$solrHome/collection1 $BASE/$solrHome/samplePeople
   cp -rf $BASE/$solrHome/samplePeople $BASE/$solrHome/sampleRoom
   cp -rf $BASE/$solrHome/samplePeople $BASE/$solrHome/sampleSocialmessage
   cp -rf $BASE/$solrHome/samplePeople  $BASE/$solrHome/sampleDirectory

   echo "create solr.xml in $BASE/$solrHome"
   echo "Removing existing solr.xml" 
   > $BASE/$solrHome/solr.xml
   echo "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>" >> $BASE/$solrHome/solr.xml
   echo "<solr persistent=\"true\" sharedLib=\"lib\">" >> $BASE/$solrHome/solr.xml
   echo "<cores adminPath=\"/admin/cores\" zkClientTimeout=\"$zkClientTimeout\" host=\"$hostSolr\" hostPort=\"$solrHttpPort\" hostContext=\"solr\">" >> $BASE/$solrHome/solr.xml
   echo "</cores></solr>" >> $BASE/$solrHome/solr.xml
fi
echo "Copying over solr schema for Symphony"
cp $installDir/solr.directory.schema.xml $BASE/$solrHome/sampleDirectory/conf/schema.xml
cp $installDir/solr.room.schema.xml $BASE/$solrHome/sampleRoom/conf/schema.xml
cp $installDir/solr.socialmessage.schema.xml $BASE/$solrHome/sampleSocialmessage/conf/schema.xml
cp $installDir/solrconfig.xml $BASE/$solrHome/sampleDirectory/conf
cp $installDir/solrconfig.xml $BASE/$solrHome/sampleRoom/conf
cp $installDir/solrconfig.xml $BASE/$solrHome/sampleSocialmessage/conf
cp $installDir/twittertypes.txt $BASE/$solrHome/sampleSocialmessage/conf
cp $installDir/twittertypes.txt $BASE/$solrHome/sampleRoom/conf

echo "Removing soft link created earlier"
rm -rf $BASE/$tomcatBase/$app-tomcat/webapps/solr.war
rm -rf $BASE/$tomcatBase/$app-tomcat/webapps/solr

echo "Copy Solr war to $BASE/$tomcatBase/$app-tomcat/webapps/solr"
mkdir $BASE/$tomcatBase/$app-tomcat/webapps/solr
cp $BASE/$solrHome/solr-${SOLR_VERSION}.war $BASE/$tomcatBase/$app-tomcat/webapps/solr/solr.war
cd $BASE/$tomcatBase/$app-tomcat/webapps/solr
$JAVA_HOME/bin/jar xvf $BASE/$tomcatBase/$app-tomcat/webapps/solr/solr.war

echo "Copy SF4J lib to $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/lib"
cp $BASE/solr-${SOLR_VERSION}/example/lib/ext/* $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/lib

echo "Copy log4j extra lib to $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/lib"
cp $installDir/apache-log4j-extras-1.1.jar $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/lib

echo "Copy log4j.xml to $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/classes"
if [ ! -d "$BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/classes" ]; then
   mkdir $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/classes
fi
cp $installDir/solr.log4j.xml $BASE/$tomcatBase/$app-tomcat/webapps/solr/WEB-INF/classes/log4j.xml

echo "Copy context.xml to $BASE/$tomcatBase/$app-tomcat/webapps/solr/META-INF"
cp $installDir/solr.context.xml $BASE/$tomcatBase/$app-tomcat/webapps/solr/META-INF/context.xml

cd $BASE/solr-${SOLR_VERSION}/example/scripts/cloud-scripts

echo "Upload and link configration to Zookeeper - directory"
sh zkcli.sh -cmd upconfig -zkhost $zkHost/$ns -confdir $BASE/$solrHome/sampleDirectory/conf -confname $collectionDirectory
sh zkcli.sh -cmd linkconfig -zkhost $zkHost/$ns -collection $collectionDirectory -confname $collectionDirectory


echo "Upload and link configration to Zookeeper - room"
sh zkcli.sh -cmd upconfig -zkhost $zkHost/$ns -confdir $BASE/$solrHome/sampleRoom/conf -confname $collectionRoom
sh zkcli.sh -cmd linkconfig -zkhost $zkHost/$ns -collection $collectionRoom -confname $collectionRoom

echo "Upload and link configration to Zookeeper - socialmessage"
sh zkcli.sh -cmd upconfig -zkhost $zkHost/$ns -confdir $BASE/$solrHome/sampleSocialmessage/conf -confname $collectionSocialMessage
sh zkcli.sh -cmd linkconfig -zkhost $zkHost/$ns -collection $collectionSocialMessage -confname $collectionSocialMessage

echo "Upload https configuration"
if [[ $hostSolr == *"-solr1.symphony.com"* ]]
then
    sh zkcli.sh -cmd putfile /clusterprops.json $installDir/clusterprops.json -zkhost $zkHost/$ns
fi

echo "Installation complete"
