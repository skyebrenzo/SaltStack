#!/bin/bash

tomcat_path=/opt/tomcat
name=ceservice

# Update server.xml
grep "Context docBase" /data/tomcat/tomcat-${name}/config/server.xml
sed -i '/Context docBase/d' /data/tomcat/tomcat-${name}/config/server.xml
grep "Context docBase" /data/tomcat/tomcat-${name}/config/server.xml

# Update environment.sh
cat /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/CATALINA_OPTS/s/-Xms5048m/-Xms512m/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/CATALINA_OPTS/s/-Xmx5048m/-Xmx512m/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/CATALINA_OPTS/s/MaxPermSize=256m/MaxPermSize=100m/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/Dcom.sun.management.jmxremote.port/s/10483/10484/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/Dserver.port/s/8443/8444/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/Dajp.port/s/8009/8010/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/Dserver.command.port/s/8005/8006/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/Dmax.threads/s/3000/200/' /data/tomcat/tomcat-${name}/config/environment.sh
sed -i '/-Xdebug/d' /data/tomcat/tomcat-${name}/config/environment.sh
cat /data/tomcat/tomcat-${name}/config/environment.sh

# Create symlinks
ln -s $tomcat_path/extensions $tomcat_path/tomcat-$name/extensions
ln -s $tomcat_path/symphony_cecs $tomcat_path/tomcat-$name/symphony_cecs

# Move the war file
if [ -e /opt/tomcat/webapps/$name.war ]; then
  mkdir /opt/tomcat/tmp
  cp /opt/tomcat/webapps/$name.war /opt/tomcat/tmp
  mv -f /opt/tomcat/webapps/$name.war /opt/tomcat/tomcat-$name/webapps
fi

# Delete the folder
if [ -e /opt/tomcat/tomcat-$name/webapps/$name.war ]; then
  rm -rf /opt/tomcat/webapps/$name
fi
