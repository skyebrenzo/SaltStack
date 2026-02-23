#!/bin/ksh

# Simple script to create tomcat instances
# Usage: create_instances.sh <ALL or list of instance name> [<TARGET_TOMCAT_BASE>]
#      ALL - to create all instances: datafeed dataquery ingestor maestro messagestore retention webcontroller solr search eventmoderator index messageprocessor inputgateway outputgateway infobarrier storage symphony-user-resolver
#      or <instance name>  - to create just one instance
#

TARGET_TOMCAT_BASE=/data/tomcat

DISTR_DOWNLOAD_URL=http://www.us.apache.org/dist/tomcat/tomcat-7/v7.0.59/bin/apache-tomcat-7.0.59.tar.gz
DISTR_NAME=apache-tomcat-7.0.59

JAVA_HOME=/usr/java/latest

function createOneTomcatInstance {
	sslEnabled=$1
	app=$2
	https=$3
	http=$4
	ajp=$5
	shutdown=$6

	echo " sslEnabled=$sslEnabled"
	echo " instance=$app"
	echo " httpsport=$https"
	echo " httpport=$http"
	echo " ajpport=$ajp"
	echo " shutdownport=$shutdown"

	if [  -d "$TARGET_TOMCAT_BASE/$app-tomcat" ]; then
	        rm -rf  ${TARGET_TOMCAT_BASE}/$app-tomcat
	fi
  cp -r ${TARGET_TOMCAT_BASE}/${DISTR_NAME} ${TARGET_TOMCAT_BASE}/$app-tomcat

	tomcatXmx="2048m"

	if [[ $app = "datafeed" ]];then
		tomcatXmx="3072m"
		echo "updating datafeed max heap to $tomcatXmx"
	fi

	if [[ $app = "search" ]];then
		tomcatXmx="3072m"
		echo "updating search max heap to $tomcatXmx"
	fi

	if [[ $app = "infobarrier" ]];then
		tomcatXmx="4096m"
		echo "updating infobarrier max heap to $tomcatXmx"
	fi

    echo "Create setenv.sh"
    > ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    echo "export CATALINA_BASE=${TARGET_TOMCAT_BASE}/$app-tomcat" >> ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    echo "export CATALINA_HOME=${TARGET_TOMCAT_BASE}/$app-tomcat" >> ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    echo "export CATALINA_OPTS='-Dfile.encoding=UTF8 \
-Xss256k \
-Xms1024m \
-Xmx${tomcatXmx} \
-XX:MaxPermSize=265m \
-XX:+AggressiveOpts \
-XX:+HeapDumpOnOutOfMemoryError \
-XX:+DisableExplicitGC \
-XX:+PrintGCTimeStamps \
-XX:+PrintGCDetails \
-XX:+UnlockDiagnosticVMOptions \
-XX:+LogVMOutput \
-XX:LogFile=\$CATALINA_BASE/logs/jvm.log \
-XX:+PrintGCDetails -Dsun.net.inetaddr.ttl=0 \
-Dnetworkaddress.cache.ttl=0 \
-Xloggc:\$CATALINA_BASE/logs/servergc.log'">> ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    echo "export CATALINA_PID=\$CATALINA_BASE/run/catalina.pid" >> ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    echo "export JAVA_OPTS='-Dkafka.client.security.properties=\$CATALINA_HOME/lib/client.security.properties -Djavax.net.ssl.trustStore=/data/certs/tomcat/tomcat.truststore -Dsession.cookie.domain=.symphony.com -Daccess.control.allow.origin=symphony.com'" >> ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh
    chmod a+x ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/setenv.sh

    echo "Making run directory to put catalina.pid file"
    mkdir ${TARGET_TOMCAT_BASE}/$app-tomcat/run
    > ${TARGET_TOMCAT_BASE}/$app-tomcat/run/catalina.pid

    echo "Remove manager and host-manager logs"
    sed -i "s/3manager.org.apache.juli.FileHandler, 4host-manager.org.apache.juli.FileHandler,//g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/logging.properties

    echo "Change AJP port number for $app"
    sed -i "s/8009/$ajp/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

    echo "Change SHUTDOWN port number for $app"
    sed -i "s/8005/$shutdown/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

    echo "Chinstaange autoDeploy to false for $app"
    sed -i "s/autoDeploy=\"true\"/autoDeploy=\"false\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

    echo "Add URI encoding for $app"
    sed -i "s/<Connector /<Connector URIEncoding=\"UTF-8\" maxHttpHeaderSize=\"65536\" /g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

    echo "Update shutdown script for $app"
    sed -i "s/stop/stop 5 -force/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/bin/shutdown.sh

    echo "Create keys directory and copy keys file"
    mkdir ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/keys
    if [ -f ${TARGET_TOMCAT_BASE}/symphonysession.keys ]; then
        cp ${TARGET_TOMCAT_BASE}/symphonysession.keys ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/keys/
    fi

    if [ -f ./coal_config.json ]; then
        cp ${TARGET_TOMCAT_BASE}/coal_config.json ${TARGET_TOMCAT_BASE}/$app-tomcat/lib/
    else
       echo "No coal_config.json file found to copy"
    fi
    if [ -f ./coal.properties ]; then
        cp ${TARGET_TOMCAT_BASE}/coal.properties ${TARGET_TOMCAT_BASE}/$app-tomcat/lib/
    else
       echo "No coal.properties file found to copy"
    fi
    if [ -f ./ServiceConfigurationClient.properties ]; then
        cp ${TARGET_TOMCAT_BASE}/ServiceConfigurationClient.properties ${TARGET_TOMCAT_BASE}/$app-tomcat/lib/
    else
       echo "No ServiceConfigurationClient.properties file found to copy"
    fi
    if [ -f ./client.security.properties ]; then
        cp ${TARGET_TOMCAT_BASE}/client.security.properties ${TARGET_TOMCAT_BASE}/$app-tomcat/lib/
    else
       echo "No client.security.properties file found to copy"
    fi

    if [[ $sslEnabled = "SSL" ]];then

	    echo "Enable HTTPS for $app"
	    sed -i '84 s|<!--||' ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml
	    sed -i '88 s|-->||' ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

      echo "Change HTTP port number for $app"
      sed -i "s/8080/$https/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

	    echo "Remove redirect port for $app"
    	sed -i "s/redirectPort=\"8443\"//g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

	    echo "Add keystore config for $app"
		  sed -i "s/protocol=\"HTTP\/1.1\"/protocol=\"org.apache.coyote.http11.Http11Protocol\" maxThreads=\"2000\" SSLEnabled=\"true\" scheme=\"https\" secure=\"true\" clientAuth=\"false\" sslProtocol=\"TLS\" keystoreFile=\"\/data\/certs\/tomcat\/tomcat.keystore\"  keystorePass=\"Grea8Day4Symphony!\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

		  echo "Add security constraint to web.xml if SSL enabled"
    	sed -i -f - ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/web.xml <<EOF
/<\/web-app>/i \\
        <security-constraint> \\
        <web-resource-collection> \\
          <web-resource-name>Everything is https</web-resource-name> \\
          <url-pattern>/*</url-pattern>  \\
        </web-resource-collection> \\
    \\
        <user-data-constraint>     \\
           <transport-guarantee>CONFIDENTIAL</transport-guarantee>   \\
        </user-data-constraint>   \\
        </security-constraint>  \\
EOF

  else

    echo "Change HTTP port number for $app"
    sed -i "s/8080/$http/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

	fi

	echo "Increase default # of simultaneous requests can be handled to 1000 for all"
	sed -i "s/maxThreads=\"150\"/maxThreads=\"1000\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

	if [[ $app = "maestro" ]];then
		echo "Increase # of simultaneous requests can be handled to 2000 for maestro"
		sed -i "s/maxThreads=\"1000\"/maxThreads=\"2000\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml
	fi

	if [[ $app = "webcontroller" ]];then
		echo "Increase # of simultaneous requests can be handled to 2000 for webcontroller"
		sed -i "s/maxThreads=\"1000\"/maxThreads=\"2000\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml
	fi

	if [[ $app = "dataquery" ]];then
		echo "Increase # of simultaneous requests can be handled to 2000 for dataquery"
		sed -i "s/maxThreads=\"1000\"/maxThreads=\"2000\"/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml
	fi

	if [[ $app = "datafeed" ]];then
		echo "Enable NIO for datafeed"
		sed -i "s/protocol=\"org.apache.coyote.http11.Http11Protocol\"/protocol=\"org.apache.coyote.http11.Http11NioProtocol\" acceptCount=\"500\" acceptorThreadCount=\"2\" executor=\"mainpool\" maxKeepAliveRequests=\"1\" /g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml

		echo "Add Executor configs"
		sed -i "s/<Service name=\"Catalina\">/<Service name=\"Catalina\"> <Executor name=\"mainpool\" namePrefix=\"lc-$app-exec-\" maxThreads=\"1000\" minSpareThreads=\"100\"\/>/g" ${TARGET_TOMCAT_BASE}/$app-tomcat/conf/server.xml
	fi
}

####################### END of function      ###############


if [ $# -lt 1 ];
then
    echo "Usage: create_instances.sh <ALL or list of instance name>  [<TARGET_TOMCAT_BASE>]"
    echo "       instances are: datafeed dataquery ingestor maestro messagestore webcontroller search index login solr"
    exit 100
fi
instancename=$1
echo "instancename=$instancename"

#get target directory as second param
if [ $# -gt 1 ];
then
    TARGET_TOMCAT_BASE=$2
fi

set -A instances datafeed dataquery ingestor maestro messagestore search index login webcontroller solr
set -A httpsport 8483 8383 8283 8183 8683 8983 9183 8083 8583 8883
set -A httpport 8480 8380 8280 8180 8680 8980 9180 8080 8580 8880
set -A ajpport 8409 8309 8209 8109 8609 8909 9109 8009 8509 8809
set -A shutdownport 8405 8305 8205 8105 8605 8905 9105 8005 8505 8805
set -A sslOrNoSSL SSL SSL SSL SSL SSL SSL SSL SSL SSL SSL

echo "shutdown instances, if exists"
let a=0
while [[ $a -lt ${#instances[*]} ]] ; do
  current=${instances[$a]}
  if [  -d "${TARGET_TOMCAT_BASE}/${current}-tomcat" ]; then
	   ${TARGET_TOMCAT_BASE}/${current}-tomcat/bin/shutdown.sh
	fi
  let a+=1
done

echo "Removing existing tomcat instances, if exists"
if [[ $instancename = "ALL" ]];then
	if [  -d "$TARGET_TOMCAT_BASE" ]; then
	        rm -rf  $TARGET_TOMCAT_BASE/*-tomcat
	else
	  mkdir ${TARGET_TOMCAT_BASE}
	fi
fi

# copy config files to the target dir
if [ -f ./startup.sh ]; then
    cp ./startup.sh ${TARGET_TOMCAT_BASE}/startup.sh
    sed -i 's#TOMCAT_DIR=.*$#TOMCAT_DIR='"$TARGET_TOMCAT_BASE"'#g' ${TARGET_TOMCAT_BASE}/startup.sh
    sed -i 's#JAVA_HOME=.*$#JAVA_HOME='"$JAVA_HOME"'#g' ${TARGET_TOMCAT_BASE}/startup.sh
fi
if [ -f ./shutdown.sh ]; then
    cp ./shutdown.sh ${TARGET_TOMCAT_BASE}/shutdown.sh
		sed -i 's#TOMCAT_DIR=.*$#TOMCAT_DIR='"$TARGET_TOMCAT_BASE"'#g' ${TARGET_TOMCAT_BASE}/shutdown.sh
		sed -i 's#JAVA_HOME=.*$#JAVA_HOME='"$JAVA_HOME"'#g' ${TARGET_TOMCAT_BASE}/shutdown.sh
fi
if [ -f ./coal_config.json ]; then
    cp ./coal_config.json ${TARGET_TOMCAT_BASE}/coal_config.json
fi
if [ -f ./coal.properties ]; then
    cp ./coal.properties ${TARGET_TOMCAT_BASE}/coal.properties
fi
if [ -f ./client.security.properties ]; then
    cp ./client.security.properties ${TARGET_TOMCAT_BASE}/client.security.properties
fi
if [ -f ./ServiceConfigurationClient.properties ]; then
    cp ./ServiceConfigurationClient.properties ${TARGET_TOMCAT_BASE}/ServiceConfigurationClient.properties
fi
if [ -f ./symphonysession.keys ]; then
    cp ./symphonysession.keys ${TARGET_TOMCAT_BASE}/symphonysession.keys
fi

# download distributive
cd ${TARGET_TOMCAT_BASE}
#wget ${DISTR_DOWNLOAD_URL}
tar -xzf ${TARGET_TOMCAT_BASE}/${DISTR_NAME}.tar.gz
rm ${DISTR_NAME}.tar.gz

if [[ $instancename = "ALL" ]];then
	let a=0
	while [[ $a -lt ${#instances[*]} ]] ; do

      if [[ "solr" !=  ${instances[$a]}  ]]; then
        app=${instances[$a]}
        https=${httpsport[$a]}
        http=${httpport[$a]}
        ajp=${ajpport[$a]}
        shutdown=${shutdownport[$a]}
        sslEnabled=${sslOrNoSSL[$a]}
	    fi

	    createOneTomcatInstance $sslEnabled $app $https $http $ajp $shutdown
	    let a+=1
	done
else
	#until [[ $# -eq 0 ]];do
	    instancename=$1
	   	let foundIndex=-1
		let a=0
		while [[ $a -lt ${#instances[*]} ]] ; do

	        if [[ $instancename ==  ${instances[$a]}  ]]; then
	            echo "Match found at index: $a"
	            let foundIndex=$a
	            break
	        fi
		    let a+=1
	    done
	    if [[ $foundIndex = -1  ]]; then
	       echo "Instsance name $instancename is not expected, should be one of these:"
	       echo "    datafeed dataquery ingestor maestro messagestore webcontroller search index login solr"
	       exit 100
	    fi
	    app=${instances[$foundIndex]}
	    https=${httpsport[$foundIndex]}
	    http=${httpport[$foundIndex]}
	    ajp=${ajpport[$foundIndex]}
	    shutdown=${shutdownport[$foundIndex]}
	   	sslEnabled=${sslOrNoSSL[$foundIndex]}

	    createOneTomcatInstance $sslEnabled $app $https $http $ajp $shutdown

	#   shift
	#done

fi

rm -fr ${DISTR_NAME}
rm ${TARGET_TOMCAT_BASE}/coal_config.json
rm ${TARGET_TOMCAT_BASE}/client.security.properties
rm ${TARGET_TOMCAT_BASE}/coal.properties
rm ${TARGET_TOMCAT_BASE}/ServiceConfigurationClient.properties
rm ${TARGET_TOMCAT_BASE}/symphonysession.keys


chmod 0755 ${TARGET_TOMCAT_BASE}/startup.sh
chmod 0755 ${TARGET_TOMCAT_BASE}/shutdown.sh

echo "Installation complete"


