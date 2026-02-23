#!/bin/bash
#
# Description:
#   - this script is used to configure and start symphony using instance metadata for context
#   - it is intended to be the first script that is run by Docker "Symphony App" containers
#   - it can also be the first script that is run by AWS Auto-Scale Group Images
#   - using a single secure Vault access token, this script attempts to configure this instance
#     to run the Symphony Web Application
#   - run this script once to "prep" (install/configure) this instance
#   - after "prep" - you can copy and use the instance image for AWS Auto-Scaling
#   - run this script at instance start time to restart all services on this instance
#   - this script attempts to be idempotent and can be safely run multiple times
#   - the first run ("prep") will take time to download/install/config, subsequent runs
#     should be fast (e.g. restarting this instance)
#
# Usage:
#   startup_flex.sh [CMD]
#   startup_flex.sh [CMD] [POD_NAME] [APP_ID] [USER_ID] [CONSUL_KEY]
#
# Examples:
#   startup_flex.sh prep
#   startup_flex.sh clean
#   startup_flex.sh run sym-qa22-qa-chat-glb-1 <APP_ID> <USER_ID> <CONSUL_KEY>
#
# POD_NAME
#   if $POD_NAME is not specified as an argument or in the environment,
#   this script will attempt to retrieve it from the instance metadata
#
# APP_ID / USER_ID
#   these are used to gain an access token to query Vault for secure secrets
#   if $APP_ID and $USER_ID are not specified as arguments or in the environment,
#   this script will attempt to retrieve them from the instance metadata
#
# CONSUL_KEY
#   encoding key used by consul agents as part of the gossip cluster communications protocol
#   if $CONSUL_KEY is not specified as an argument or in the environment,
#   this script will attempt to retrieve it from the instance metadata
#
# Dependencies
#   - the init_package function installs needed packages (e.g. jq package)
#   - the init_ssl function sets up SSL for Vault and adds the GoDaddy cert in /etc/pki/ca-trust/source/anchors
#
# TODO
#   - although we can retrieve keys from Vault to encrypt/decrypt volumes and mount /data,
#     the ideal model would be to make this instance "stateless" and store no sensitive info
#     on this instance - this will allow this instance to be "transient" that can come-and-go
#     depending on the load of the POD - therefore, we should send logs off to remote POD loghost
#
# META-DATA
#   - this script needs meta-data set before starting instance:
#       pod_name: <POD_NAME>
#       vault_app_id: <VAULT_APP_ID>
#       vault_user_id: <VAULT_USER_ID>
#       consul_key: <CONSUL_KEY>
#
# Command Line Args
if [ ! -z "$2" ]
then
  export POD_NAME=$2
fi
if [ ! -z "$3" ]
then
  export VAULT_APP_ID=$3
fi
if [ ! -z "$4" ]
then
  export VAULT_USER_ID=$4
fi
if [ ! -z "$5" ]
then
  export CONSUL_KEY=$5
fi

# Instance Metadata URLs (Google Compute Engine):
GCE_METADATA_BASE_URL='http://metadata.google.internal/computeMetadata/v1/'
GCE_METADATA_URL='http://metadata.google.internal/computeMetadata/v1/instance/'
GCE_USERDATA_URL='http://metadata.google.internal/computeMetadata/v1/instance/attributes/'

# Instance Metadata URLs (Amazon Web Services):
AWS_METADATA_BASE_URL='http://169.254.169.254/latest/'
AWS_METADATA_URL='http://169.254.169.254/latest/meta-data/'
AWS_USERDATA_URL='http://169.254.169.254/latest/user-data/'

# Vault URLs
export VAULT_BASE_URL="https://vault-dev.symphony.com:8200"
export VAULT_LOGIN_URL="$VAULT_BASE_URL/v1/auth/app-id/login"

# Tomcat Vars
TOMCAT_DATA_DIR='/data/tomcat'

# Nginx Vars
NGINX_DATA_DIR='/data/nginx'

# Misc
OUT_DIR='/tmp/flex'
CURL_ARGS='--silent'
#CURL_ARGS=''
CURL="curl $CURL_ARGS"
CURL_RETRY="curl $CURL_ARGS --retry 5 --retry-delay 2"

HOSTNAME=$(hostname)
DOMAIN='symphony.com'
OS_USER='centos'
OS_GROUP='centos'

# Symphony Web Apps
SYMPHONY_WEBAPPS='
  appstore
  container-manager
  cloud-log-harvester
  datafeed
  dataquery
  disclaimer
  efmanager
  esquery
  index
  infobarrier
  ingestor
  keystore
  libs
  login
  maestro
  messageprocessor
  messagestore
  nexus-agent
  nexus-pod
  pod
  podprivate
  profanityfilter
  pubnub
  retention
  search
  service
  sessionauth
  settings-web
  usersearch
  webcontroller
'

SYMPHONY_WEBCLIENTS='
  admin
  client
  login
'

function usage() {
  echo "$0 <CMD> [POD_NAME] [APP_ID] [USER_ID]"
  echo
  echo "Required Command:"
  echo "  prep       - installs basic common pkgs and configs"
  echo "               configures base AMI into 'prepped' state"
  echo
  echo "  clean      - removes POD-specific pkgs and configs"
  echo "               cleans instance, ready to be 'prepped' again"
  echo
  echo "  run        - starts services and applications"
  echo
  echo
  echo "Optional Args: if not specified, retrieved from instance Meta-Data"
  echo "  POD_NAME   - name of pod"
  echo "  APP_ID     - ID of app used for Vault token lookup"
  echo "  USER_ID    - ID of user used for Vault token lookup"
}

function setup_packages() {
  if [ ! -f /bin/jq ]
  then
    yum -y install jq
  fi
  if [ ! -f /bin/curl ]
  then
    yum -y install curl
  fi
  if [ ! -f /bin/unzip ]
  then
    yum -y install unzip
  fi
  if [ ! -L /usr/java/latest ]
  then
    install_java7
    #install_java8
    setup_java_links
    setup_java_perms
    setup_java_limits
  fi
}

function install_java7() {
  JAVA_HOME='/usr/java/jdk1.7.0_55'
  yum -y install jdk
  if [ ! -f '/data/images/jce_policy-7-jce_policy-7.zip' ]
  then
    mkdir -p /data/images
    cd /data/images
    $CURL -o jce_policy-7-jce_policy-7.zip $SERVICES_REPO_BASE_URL/jce_policy-7/jce_policy-7/jce_policy-7/jce_policy-7-jce_policy-7.zip
    unzip -o jce_policy-7-jce_policy-7.zip
    chown -R $OS_USER.$OS_GROUP jce_policy-7-jce_policy-7.zip UnlimitedJCEPolicy
    cd UnlimitedJCEPolicy
    cp *.jar /usr/java/jdk1.7.0_55/jre/lib/security/
  fi
}

function install_java8() {
  JAVA_HOME='/usr/java/jdk1.8.0_73'
  yum -y install java-1.8.0-oraclejdk
}

function setup_java_links() {
  alternatives --install /usr/bin/java java /usr/java/$JAVA_HOME/jre/bin/java 100000
  alternatives --set java /usr/java/$JAVA_HOME/jre/bin/java
  alternatives --install /usr/bin/javaws javaws /usr/java/$JAVA_HOME/bin/javaws 100000
  alternatives --set javaws /usr/java/$JAVA_HOME/bin/javaws
  alternatives --install /usr/bin/javac javac /usr/java/$JAVA_HOME/bin/javac 100000
  alternatives --set javac /usr/java/$JAVA_HOME/bin/javac
  alternatives --install /usr/bin/jar jar /usr/java/$JAVA_HOME/bin/jar 100000
  alternatives --set jar /usr/java/$JAVA_HOME/bin/jar
  rm -f /usr/java/default
  ln -s /usr/java/latest /usr/java/default
  rm -f /usr/java/latest
  ln -s $JAVA_HOME /usr/java/latest

  mkdir -p /usr/lib/jvm
  chown root.root /usr/lib/jvm
  chmod 755 /usr/lib/jvm
  ln -s /usr/java/default /usr/lib/jvm/java
}

function setup_java_perms() {
  cd $JAVA_HOME
  chmod -R 644 .
  find . -type d -print | xargs chmod 755
  chmod -R 755 ./bin
  chmod -R 755 ./jre/bin

  echo 'JAVA_HOME="/usr/java/latest"' >> /home/$OS_USER/.bash_profile
}

function setup_java_limits() {
  cat >> /etc/security/limits.d/20-nproc.conf <<END_OF_NPROC_CONF
*          soft     nproc          65535
*          hard     nproc          65535
*          soft     nofile         65535
*          hard     nofile         65535
END_OF_NPROC_CONF
  chmod 644 /etc/security/limits.d/20-nproc.conf
}

# function init_ssl() {
#   if [ ! -f '/etc/pki/ca-trust/source/anchors/gdig2.crt' ]
#   then
#     echo "init_ssl: installing GoDaddy Intermediate Certificate"
#     $CURL -o /etc/pki/ca-trust/source/anchors/gdig2.crt https://certs.godaddy.com/repository/gdig2.crt
#     ls -ali /etc/pki/ca-trust/source/anchors/*
#     /bin/update-ca-trust
#   fi
# }

function init_selinux() {
  sed -i s/enforcing/disabled/ /etc/selinux/config
  setenforce 0
}

function init_dns() {
  sed -i 's/search .*$/search ec2.internal symphony.com/' /etc/resolv.conf
}

function init_cloud_provider() {
  RC=$($CURL -I -X GET $GCE_METADATA_URL -H "Metadata-Flavor: Google" | head -n 1 | cut -d$' ' -f2)
  if [ "$RC" == "200" ]
  then
    export CLOUD_PROVIDER='GCP'
    echo "Cloud Provider: $CLOUD_PROVIDER"
  else
    RC=$($CURL -I -X GET $AWS_METADATA_URL | head -n 1 | cut -d$' ' -f2)
    if [ "$RC" == "200" ]
    then
      export CLOUD_PROVIDER='AWS'
      echo "Cloud Provider: $CLOUD_PROVIDER"
    else
      echo "ERROR: unable to determine cloud provider"
      exit 1
    fi
  fi
}

function init_os_patches() {
  if [ "$CLOUD_PROVIDER" == 'AWS' ]
  then
    ethtool -K eth0 tso off
    ethtool -K eth0 sg off
  fi
}

function get_meta_data() {
  local META_KEY="$1"
  local META_VAL=''
  if [ "$CLOUD_PROVIDER" == 'GCP' ]
  then
    META_VAL=$($CURL $GCE_USERDATA_URL/$META_KEY -H "Metadata-Flavor: Google")
  fi
  if [ "$CLOUD_PROVIDER" == 'AWS' ]
  then
    META_VAL=$($CURL $AWS_USERDATA_URL | grep $META_KEY | awk -F':' '{print $2}' | sed 's/^ *//')
  fi
  echo "$META_VAL"
}

function init_pod() {
  if [ -z "$POD_NAME" ]
  then
    export POD_NAME=$(get_meta_data 'pod_name')
  fi
  if [ -z "$CONSUL_KEY" ]
  then
    export CONSUL_KEY=$(get_meta_data 'consul_key')
  fi
  export TEST1=$(get_meta_data 'test1')
  export TEST2=$(get_meta_data 'test2')
  export TEST3=$(get_meta_data 'test3')

  # ENV of "sym-qa22-qa-chat-glb-1" is "qa"
  export POD_ENV=$(echo $POD_NAME | awk -F'-' '{print $3}')
  CLIENT_SHORT=$(echo $POD_NAME | awk -F'-' '{print $1}')

  echo "POD: $POD_NAME"
  echo "POD_ENV: $POD_ENV"
  echo "HOSTNAME: $HOSTNAME"
}

function get_pillar_data() {
  local KEY="$1"
  local DEFAULT_VAL="$2"
  local VAL=''
  VAL=$($CURL_RETRY http://127.0.0.1:8500/v1/kv/salt/pillar/$POD_ENV/pods/$POD_NAME/$POD_NAME/$KEY | jq -r '.[0].Value' | base64 -d)

  if [ -z "$VAL" ]
  then
    VAL=$($CURL_RETRY http://127.0.0.1:8500/v1/kv/salt/pillar/$POD_ENV/pods/pod_defaults/pod_defaults/$KEY | jq -r '.[0].Value' | base64 -d)
  fi

  if [ -z "$VAL" ]
  then
    echo "$DEFAULT_VAL"
  else
    echo "$VAL"
  fi
}

function init_vault() {
  if [ -z "$VAULT_APP_ID" ]
  then
    VAULT_APP_ID=$(get_meta_data 'vault_app_id')
  fi
  if [ -z "$VAULT_USER_ID" ]
  then
    VAULT_USER_ID=$(get_meta_data 'vault_user_id')
  fi

  # get access token from vault
  $CURL -o $OUT_DIR/login.out --tlsv1 -X POST -d '{"app_id":"'"$VAULT_APP_ID"'", "user_id":"'"$VAULT_USER_ID"'"}' $VAULT_LOGIN_URL
  export VAULT_TOKEN=`jq -r '.auth.client_token' $OUT_DIR/login.out`
  #echo "TEST (REMOVE) - VAULT_TOKEN: $VAULT_TOKEN"
}

function get_crypt_key() {
  # get volume crypt key
  $CURL -o $OUT_DIR/boot.json --retry 50 --retry-delay 5 --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/boot/$POD_NAME
  CRYPTSETUP_KEY=`jq -r '.data.cryptsetup_key' $OUT_DIR/boot.json`
  #echo "TEST (REMOVE) - CRYPTSETUP_KEY: $CRYPTSETUP_KEY"
}

function setup_volumes() {
  # setup/mount /data
  # TODO: check for /dev/xvd* and mount as needed
  echo "setup_volumes..."
  get_crypt_key

  FS_DEV='/dev/xvdf'
  FS_DATA_MAP='data'
  FS_DATA_MAP_DEV="/dev/mapper/$FS_DATA_MAP"
  FS_DATA_MOUNT='/data'
  #echo "mounting /data..."
  #echo $CRYPTSETUP_KEY | cryptsetup luksOpen $FS_DEV $FS_DATA_MAP
  #mount $FS_DATA_MAP_DEV $FS_DATA_MOUNT
}

function get_symphony_repo_login() {
  $CURL -o $OUT_DIR/sym_repo.json --retry 50 --retry-delay 5 --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/pods/pod_defaults
  REPO_USER=`jq -r '.data.repo_user' $OUT_DIR/sym_repo.json`
  REPO_PW=`jq -r '.data.repo_pw' $OUT_DIR/sym_repo.json`
  REPO_URL="https://$REPO_USER:$REPO_PW@repo.symphony.com"
  echo "REPO_USER: $REPO_USER"
  echo "REPO_PW: $REPO_PW"
  echo "REPO_URL: $REPO_URL"
}

function config_services_repo() {
  SERVICES_REPO_BASE_URL="https://$REPO_USER:$REPO_PW@repo.symphony.com/artifactory/simple/services"
  if [ ! -f /etc/yum.repos.d/symphony_services.repo ]
  then
    cat > /etc/yum.repos.d/symphony_services.repo <<END_OF_SERVICES_REPO_CONFIG
[symphony_services]
gpgcheck=0
humanname=Symphony Artifactory - Services
baseurl=https://$REPO_USER:$REPO_PW@repo.symphony.com/artifactory/simple/services/
name=Symphony Artifactory - Services
END_OF_SERVICES_REPO_CONFIG
    yum clean all
  fi
}

function config_symphony_repo() {
  if [ "$POD_ENV" == 'dev' ]
  then
    DEFAULT_REPO='cip-local-dev'
  fi
  if [ "$POD_ENV" == 'qa' ]
  then
    DEFAULT_REPO='cip-local-dev'
  fi
  if [ "$POD_ENV" == 'uat' ]
  then
    DEFAULT_REPO='sbe-local-uat'
  fi
  if [ "$POD_ENV" == 'prod' ]
  then
    DEFAULT_REPO='sbe-local-prod'
  fi

  SBE_REPO=$(get_pillar_data 'sbe_repo' "$DEFAULT_REPO")
  SFE_REPO=$(get_pillar_data 'sfe_repo' "$SBE_REPO")

  if [ ! -f /etc/yum.repos.d/symphony_sbe_$POD_ENV.repo ]
  then
    cat > /etc/yum.repos.d/symphony_sbe_$POD_ENV.repo <<END_OF_SBE_REPO_CONFIG
[symphony_sbe_$POD_ENV]
name=Symphony Artifactory - Backend
enabled=1
baseurl=https://$REPO_USER:$REPO_PW@repo.symphony.com/artifactory/simple/$SBE_REPO
humanname=Symphony Artifactory - Backend
gpgcheck=0
END_OF_SBE_REPO_CONFIG
    yum clean all
  fi

  if [ ! -f /etc/yum.repos.d/symphony_sfe_$POD_ENV.repo ]
  then
    cat > /etc/yum.repos.d/symphony_sfe_$POD_ENV.repo <<END_OF_SFE_REPO_CONFIG
[symphony_sfe_$POD_ENV]
name=Symphony Artifactory - Frontend
enabled=1
baseurl=https://$REPO_USER:$REPO_PW@repo.symphony.com/artifactory/simple/$SFE_REPO
humanname=Symphony Artifactory - Frontend
gpgcheck=0
END_OF_SFE_REPO_CONFIG
    yum clean all
  fi
}

function setup_services_repo() {
  echo "setup_services_repo..."
  if [ ! -f /etc/yum.repos.d/epel.repo ]
  then
    yum -y install epel-release
  fi

  if [ ! -f /etc/yum.repos.d/symphony_services.repo ]
  then
    config_services_repo
  fi
}

function setup_symphony_repo() {
  echo "setup_symphony_repo..."
  if [ ! -f /etc/yum.repos.d/symphony_sbe.repo -o ! -f /etc/yum.repos.d/symphony_sfe.repo ]
  then
    config_symphony_repo
  fi
}

function get_tomcat_keystore() {
  # get tomcat keystore
  $CURL -o $OUT_DIR/tc_keystore.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/common/tomcat/keystore
  jq -r '.data.value' $OUT_DIR/tc_keystore.json | base64 -d > $OUT_DIR/tc_keystore

  cp -p $OUT_DIR/tc_keystore $TOMCAT_DATA_DIR/certs/tomcat.keystore
  chown tomcat.tomcat $TOMCAT_DATA_DIR/certs/tomcat.keystore
}

function get_tomcat_keystore_pw() {
  # get tomcat keystore password
  $CURL -o $OUT_DIR/tc_keystore_pw.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/common/tomcat/keystore_pw
  TOMCAT_KEYSTORE_PW=`jq -r '.data.value' $OUT_DIR/tc_keystore_pw.json`
}

function get_kafka_client_keystore() {
  # get kafka client keystore
  $CURL -o $OUT_DIR/kc_keystore.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/common/kafka/client/keystore
  jq -r '.data.value' $OUT_DIR/kc_keystore.json | base64 -d > $OUT_DIR/kc_keystore

  cp -p $OUT_DIR/kc_keystore $TOMCAT_DATA_DIR/certs/client.keystore
  chown tomcat.tomcat $TOMCAT_DATA_DIR/certs/client.keystore
}

function get_kafka_client_keystore_pw() {
  # get kafka client keystore password
  $CURL -o $OUT_DIR/kc_keystore_pw.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/pods/common/kafka/client/keystore_pw
  KAFKA_CLIENT_KEYSTORE_PW=`jq -r '.data.value' $OUT_DIR/kc_keystore_pw.json`
}

function get_nginx_ssl_certs() {
  mkdir -p $NGINX_DATA_DIR/certs

  $CURL -o $OUT_DIR/elk-fe-crt.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/common/nginx/elk-fe-crt
  jq -r '.data.value' $OUT_DIR/elk-fe-crt.json > $OUT_DIR/elk-fe.crt

  $CURL -o $OUT_DIR/elk-fe-key.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/common/nginx/elk-fe-key
  jq -r '.data.value' $OUT_DIR/elk-fe-key.json > $OUT_DIR/elk-fe.key

  $CURL -o $OUT_DIR/symphony-public-chain.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" \
           $VAULT_BASE_URL/v1/secret/$POD_ENV/common/certs/symphony-public-chain
  jq -r '.data.value' $OUT_DIR/symphony-public-chain.json > $OUT_DIR/symphony-public-chain.pem

  $CURL -o $OUT_DIR/symphony-private.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" \
           $VAULT_BASE_URL/v1/secret/$POD_ENV/common/certs/symphony-private
  jq -r '.data.value' $OUT_DIR/symphony-private.json > $OUT_DIR/symphony-private.pem

  cp -p $OUT_DIR/elk-fe.crt $NGINX_DATA_DIR/certs/elk-fe.crt
  cp -p $OUT_DIR/elk-fe.key $NGINX_DATA_DIR/certs/elk-fe.key
  cp -p $OUT_DIR/symphony-public-chain.pem $NGINX_DATA_DIR/certs/symphony-public-chain.pem
  cp -p $OUT_DIR/symphony-private.pem $NGINX_DATA_DIR/certs/symphony-private.pem

  chown -R nginx.nginx $NGINX_DATA_DIR
}

function get_softhsm() {
  $CURL -o $OUT_DIR/hsm.json --tlsv1 -H "X-Vault-Token:$VAULT_TOKEN" $VAULT_BASE_URL/v1/secret/$POD_ENV/pods/$POD_NAME/hsm
  jq -r '.data.value' $OUT_DIR/hsm.json | base64 -d > $TOMCAT_DATA_DIR/config/$POD_NAME-hsm.jck
  chown tomcat.tomcat $TOMCAT_DATA_DIR/config/$POD_NAME-hsm.jck
  chmod 640 $TOMCAT_DATA_DIR/config/$POD_NAME-hsm.jck
}

function get_zk_quorum() {
  # get zk quorum address from consul
  ZK_QUORUM=$(get_pillar_data 'zk_quorum')
}

function config_consul() {
  echo "config_consul..."
  mkdir -p /opt/consul/bin
  mkdir -p /data/consul/conf
  mkdir -p /data/consul/data

  # Consul Executable
  cd /opt/consul/bin
  #$CURL -o consul_0.6.4_linux_amd64.zip https://releases.hashicorp.com/consul/0.6.4/consul_0.6.4_linux_amd64.zip
  $CURL -o consul_0.6.3_linux_amd64.zip $REPO_URL/artifactory/simple/services/consul/consul/0.6.3/consul_0.6.3_linux_amd64.zip
  unzip -o consul_0.6.3_linux_amd64.zip

  # Consul Config
  CONSUL_NODE_NAME=`hostname`
  if [ "$CLOUD_PROVIDER" == 'GCP' ]
  then
    CONSUL_DATA_CENTER='guse1'
  fi

  if [ "$CLOUD_PROVIDER" == 'AWS' ]
  then
    CONSUL_DATA_CENTER='ause1'
  fi

  CONSUL_SERVER="consul-$POD_ENV.symphony.com"

  cd /data/consul/conf
  cat > client.json <<END_OF_CONSUL_CONFIG
{
  "datacenter": "$CONSUL_DATA_CENTER",
  "node_name": "$CONSUL_NODE_NAME",
  "data_dir": "/data/consul/data",
  "enable_syslog": true,
  "log_level": "DEBUG",
  "encrypt": "$CONSUL_KEY",
  "client_addr": "127.0.0.1",
  "retry_join": ["$CONSUL_SERVER"]
}
END_OF_CONSUL_CONFIG

  cat > /etc/systemd/system/consul.service <<END_OF_CONSUL_SYSTEMD
[Unit]
Description=Consul
After=network.target

[Service]
User=root
Group=root
SyslogIdentifier=consul
LimitNOFILE=65535
ExecStart=/opt/consul/bin/consul agent -config-dir /data/consul/conf

[Install]
WantedBy=multi-user.target
END_OF_CONSUL_SYSTEMD

  chmod 644 /data/consul/conf/client.json
  chmod 644 /etc/systemd/system/consul.service
  systemctl enable consul
  systemctl daemon-reload
}

function config_consul_template_tomcat() {
  cat > /data/consul-template/conf/tomcat.hcl <<END_OF_CONSUL_TEMPLATE_CONF_TOMCAT
consul = "127.0.0.1:8500"
retry = "10s"
max_stale = "10m"
log_level = "debug"
pid_file = "/var/run/consul-template-tomcat.pid"
wait = "5s:10s"
vault {
  address = "https://vault-dev.symphony.com:8200"
  token = "$VAULT_TOKEN"
  renew = false
  ssl {
    enabled = true
    verify = true
  }
}
syslog {
  enabled = true
  facility = "LOCAL5"
}
deduplicate {
  enabled = true
  prefix = "consul-template/dedup/tomcat"
}
template {
  source = "/data/consul-template/templates/tomcat/environment_sh.ctmpl"
  destination = "/data/tomcat/config/environment.sh"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/service_config_props.ctmpl"
  destination = "/data/tomcat/config/ServiceConfigurationClient.properties"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/client_sec_props.ctmpl"
  destination = "/data/tomcat/config/client.security.properties"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/catalina_props.ctmpl"
  destination = "/data/tomcat/config/catalina.properties"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/context_xml.ctmpl"
  destination = "/data/tomcat/config/context.xml"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/server_xml.ctmpl"
  destination = "/data/tomcat/config/server.xml"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/log4j2_xml.ctmpl"
  destination = "/data/tomcat/config/log4j2.xml"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/tomcat/rewrite_conf.ctmpl"
  destination = "/data/tomcat/config/Catalina/$HOSTNAME/rewrite.config"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
END_OF_CONSUL_TEMPLATE_CONF_TOMCAT
  chmod 644 /data/consul-template/conf/tomcat.hcl
}

function config_consul_template_nginx() {
  cat > /data/consul-template/conf/nginx.hcl <<END_OF_CONSUL_TEMPLATE_CONF_NGINX
consul = "127.0.0.1:8500"
retry = "10s"
max_stale = "10m"
log_level = "debug"
pid_file = "/var/run/consul-template-nginx.pid"
wait = "5s:10s"
vault {
  address = "https://vault-dev.symphony.com:8200"
  token = "$VAULT_TOKEN"
  renew = false
  ssl {
    enabled = true
    verify = true
  }
}
syslog {
  enabled = true
  facility = "LOCAL5"
}
deduplicate {
  enabled = true
  prefix = "consul-template/dedup/nginx"
}
template {
  source = "/data/consul-template/templates/nginx/nginx_conf.ctmpl"
  destination = "/etc/nginx/nginx.conf"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/nginx/default_conf.ctmpl"
  destination = "/etc/nginx/conf.d/default.conf"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
template {
  source = "/data/consul-template/templates/nginx/tomcat_proxy_conf.ctmpl"
  destination = "/etc/nginx/conf.d/tomcat_proxy.conf"
  perms = 0640
  backup = true
  left_delimiter  = "{{"
  right_delimiter = "}}"
  wait = "10s:30s"
}
END_OF_CONSUL_TEMPLATE_CONF_NGINX
  chmod 644 /data/consul-template/conf/nginx.hcl
}

function config_consul_template_systemd_tomcat() {
  cat > /etc/systemd/system/consul-template-tomcat.service <<END_OF_CONSUL_TEMPLATE_SYSTEMD_TOMCAT
[Unit]
Description=Consul Template for Tomcat
After=network.target

[Service]
User=tomcat
Group=tomcat
SyslogIdentifier=consul-template-tomcat
LimitNOFILE=65535
Environment=POD_NAME=$POD_NAME
Environment=POD_ENV=$POD_ENV
Environment=HOSTNAME=$HOSTNAME
ExecStart=/opt/consul/bin/consul-template -config=/data/consul-template/conf/tomcat.hcl

[Install]
WantedBy=multi-user.target
END_OF_CONSUL_TEMPLATE_SYSTEMD_TOMCAT

  chmod 644 /etc/systemd/system/consul-template-tomcat.service
  # don't enable consul-template-tomcat service - it needs to be started by sym-flex-startup
  systemctl disable consul-template-tomcat
  systemctl daemon-reload
}

function config_consul_template_systemd_nginx() {
  cat > /etc/systemd/system/consul-template-nginx.service <<END_OF_CONSUL_TEMPLATE_SYSTEMD_NGINX
[Unit]
Description=Consul Template for NGINX
After=network.target

[Service]
User=nginx
Group=nginx
SyslogIdentifier=consul-template-nginx
LimitNOFILE=65535
Environment=POD_NAME=$POD_NAME
Environment=POD_ENV=$POD_ENV
Environment=HOSTNAME=$HOSTNAME
ExecStart=/opt/consul/bin/consul-template -config=/data/consul-template/conf/nginx.hcl

[Install]
WantedBy=multi-user.target
END_OF_CONSUL_TEMPLATE_SYSTEMD_NGINX

  chmod 644 /etc/systemd/system/consul-template-nginx.service
  # don't enable consul-template-nginx service - it needs to be started by sym-flex-startup
  systemctl disable consul-template-nginx
  systemctl daemon-reload
}

function get_consul_template() {
  local TEMPLATE_SRC="$1"
  local TEMPLATE_DEST="$2"

  $CURL -o /tmp/consul_val.json http://127.0.0.1:8500/v1/kv/$TEMPLATE_SRC
  if [ -f '/tmp/consul_val.json' -a ! -z "$TEMPLATE_DEST" ]
  then
    cat /tmp/consul_val.json | jq -r '.[0].Value' | base64 -d > $TEMPLATE_DEST
  fi
  rm -f /tmp/consul_val.json
}

function config_consul_template() {
  echo "config_consul_template..."
  mkdir -p /data/consul-template/conf
  mkdir -p /data/consul-template/templates/tomcat
  mkdir -p /data/consul-template/templates/nginx

  # Consul Template Executable
  cd /opt/consul/bin
  $CURL -o consul-template_0.15.0_linux_amd64.zip $REPO_URL/artifactory/simple/services/consul-template/consul-template/0.15.0/consul-template_0.15.0_linux_amd64.zip
  unzip -o consul-template_0.15.0_linux_amd64.zip

  config_consul_template_tomcat
  config_consul_template_systemd_tomcat

  config_consul_template_nginx
  config_consul_template_systemd_nginx

  systemctl daemon-reload

  # get the actual template(s) from Consul
  get_consul_template "consul-template/$POD_ENV/tomcat/environment_sh" "/data/consul-template/templates/tomcat/environment_sh.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/service_config_props" "/data/consul-template/templates/tomcat/service_config_props.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/client_sec_props" "/data/consul-template/templates/tomcat/client_sec_props.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/catalina_props" "/data/consul-template/templates/tomcat/catalina_props.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/context_xml" "/data/consul-template/templates/tomcat/context_xml.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/server_xml" "/data/consul-template/templates/tomcat/server_xml.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/log4j2_xml" "/data/consul-template/templates/tomcat/log4j2_xml.ctmpl"
  get_consul_template "consul-template/$POD_ENV/tomcat/rewrite_conf" "/data/consul-template/templates/tomcat/rewrite_conf.ctmpl"
  get_consul_template "consul-template/$POD_ENV/nginx/default_conf" "/data/consul-template/templates/nginx/default_conf.ctmpl"
  get_consul_template "consul-template/$POD_ENV/nginx/tomcat_proxy_conf" "/data/consul-template/templates/nginx/tomcat_proxy_conf.ctmpl"

  if [ "$CLOUD_PROVIDER" == "GCP" ]
  then
    get_consul_template "consul-template/$POD_ENV/nginx/nginx_conf_gcp" "/data/consul-template/templates/nginx/nginx_conf.ctmpl"
  else
    get_consul_template "consul-template/$POD_ENV/nginx/nginx_conf_aws" "/data/consul-template/templates/nginx/nginx_conf.ctmpl"
  fi
}

function config_tomcat() {
  echo "config_tomcat..."
  yum -y install tomcat --enablerepo=symphony_services --disablerepo=epel

  mkdir -p $TOMCAT_DATA_DIR
  chown -R tomcat.tomcat $TOMCAT_DATA_DIR
}

function config_nginx() {
  echo "config_nginx..."
  yum -y install nginx --enablerepo=symphony_services --disablerepo=epel

  mkdir -p $NGINX_DATA_DIR/log
  chown -R nginx.nginx $NGINX_DATA_DIR

  chown -R nginx.nginx /etc/nginx
  chown -R nginx.nginx /usr/share/nginx/html
  touch /etc/logrotate.d/nginx
  chown nginx.nginx /etc/logrotate.d/nginx
}

function config_nginx_index_html() {
  NGINX_REDIRECT_URL="https://$VANITY_NAME.$DOMAIN"
  cat > /usr/share/nginx/html/index.html <<END_OF_NGINX_INDEX_HTML
<!DOCTYPE HTML>
<html lang="en-US">
    <head>
        <meta charset="UTF-8">
        <meta http-equiv="refresh" content="1;url=$NGINX_REDIRECT_URL">
        <script type="text/javascript">
            window.location.href = "$NGINX_REDIRECT_URL"
        </script>
        <title>Page Redirection</title>
    </head>
    <body>
        <!-- Note: don't tell people to 'click' the link, just tell them that it is a link. -->
        If you are not redirected automatically, follow the <a href='$NGINX_REDIRECT_URL'>link to $NGINX_REDIRECT_URL</a>
    </body>
</html>
END_OF_NGINX_INDEX_HTML
  chown nginx.nginx /usr/share/nginx/html/index.html
  chmod 644 /usr/share/nginx/html/index.html
}

function config_nginx_logrotate() {
  cat > /etc/logrotate.d/nginx <<END_OF_NGINX_LOGROTATE
/data/nginx/log/*log {
    create 0644 nginx nginx
    daily
    rotate 10
    missingok
    notifempty
    compress
    sharedscripts
    postrotate
        /bin/kill -USR1 `cat /run/nginx.pid 2>/dev/null` 2>/dev/null || true
    endscript
}
END_OF_NGINX_LOGROTATE
  chown root.root /etc/logrotate.d/nginx
  chmod 644 /etc/logrotate.d/nginx
}

function setup_consul() {
  echo "setup_consul..."
  if [ ! -f /opt/consul/bin/consul -o ! -f /data/consul/conf/client.json ]
  then
    config_consul
  fi
  systemctl restart consul

  # give consul a few seconds to connect with cluster
  sleep 5
}

function setup_consul_template() {
  echo "setup_consul_template..."
  config_consul_template

  touch /var/run/consul-template-tomcat.pid
  chown tomcat.tomcat /var/run/consul-template-tomcat.pid

  touch /var/run/consul-template-nginx.pid
  chown nginx.nginx /var/run/consul-template-nginx.pid

  systemctl restart consul-template-tomcat
  systemctl restart consul-template-nginx
}

function setup_tomcat() {
  if [ ! -f /opt/tomcat/bin/start.sh -o ! -f /data/tomcat/config/environment.sh ]
  then
    config_tomcat
    get_tomcat_keystore
    get_tomcat_keystore_pw
    get_kafka_client_keystore
    get_kafka_client_keystore_pw
  fi
}

function setup_softhsm() {
  if [ ! -f "/data/tomcat/config/$POD_NAME-hsm.jck" ]
  then
    get_softhsm
  fi
}

function setup_nginx() {
  if [ ! -f /usr/sbin/nginx -o ! -d /etc/nginx ]
  then
    config_nginx
    get_nginx_ssl_certs
    config_nginx_index_html
    config_nginx_logrotate
  fi
}

function setup_common_vars() {
  VANITY_NAME=$(get_pillar_data 'vanity_name' 'unknown')
}

function setup_services_prep() {
  echo "setup_services_prep..."
  setup_common_vars
  setup_tomcat
  setup_nginx
}

function setup_services() {
  echo "setup_services..."
  setup_common_vars
  setup_tomcat
  setup_nginx
  setup_consul_template
}

function sbe_install() {
  local APP="$1"
  local VERS="$2"
  if [ -z "$VERS" ]
  then
    yum -y install $APP --enablerepo=symphony_sbe_$POD_ENV --disablerepo=symphony_sfe_$POD_ENV
  else
    yum -y install $APP-$VERS --enablerepo=symphony_sbe_$POD_ENV --disablerepo=symphony_sfe_$POD_ENV
  fi
}

function sbe_uninstall() {
  local APP="$1"
  yum -y erase "$APP"
}

function sfe_install() {
  local APP="$1"
  local VERS="$2"
  if [ -z "$VERS" ]
  then
    yum -y install $APP --enablerepo=symphony_sfe_$POD_ENV --disablerepo=symphony_sbe_$POD_ENV
  else
    yum -y install $APP-$VERS --enablerepo=symphony_sfe_$POD_ENV --disablerepo=symphony_sbe_$POD_ENV
  fi
}

function sfe_uninstall() {
  local APP="$1"
  yum -y erase "$APP"
}

function setup_web_apps() {
  CNT=$(yum list installed | grep symphony-shared | wc -l)
  if [ $CNT -gt 0 ]
  then
    echo "Symphony Web Apps Installed: $CNT"
  else
    SBE_VERS=$(get_pillar_data 'sbe_vers' '')
    INSTALL_KEYMANAGER=$(get_pillar_data 'install_keymanager' 'True')
    INSTALL_FIREHOSE=$(get_pillar_data 'install_firehose' 'True')
    INSTALL_WENGER=$(get_pillar_data 'install_wenger' 'True')
    INSTALL_XPOD=$(get_pillar_data 'install_xpod' 'True')

    for APP in $SYMPHONY_WEBAPPS
    do
      sbe_install "symphony-shared-$APP" "$SBE_VERS"
    done

    if [ "$INSTALL_KEYMANAGER" == 'true' -o "$INSTALL_KEYMANAGER" == 'True' ]
    then
      sbe_install 'symphony-shared-relay' "$SBE_VERS"
      sbe_install 'symphony-shared-keyauth' "$SBE_VERS"
    else
      sbe_uninstall 'symphony-shared-relay'
      sbe_uninstall 'symphony-shared-keyauth'
    fi

    if [ "$INSTALL_FIREHOSE" == 'true' -o "$INSTALL_FIREHOSE" == 'True' ]
    then
      sbe_install 'symphony-shared-firehose' "$SBE_VERS"
    else
      sbe_uninstall 'symphony-shared-firehose'
    fi

    if [ "$INSTALL_WENGER" == 'true' -o "$INSTALL_WENGER" == 'True' ]
    then
      sbe_install 'symphony-wenger' "$SBE_VERS"
    else
      sbe_uninstall 'symphony-wenger'
    fi

    if [ "$INSTALL_XPOD" == 'true' -o "$INSTALL_XPOD" == 'True' ]
    then
      sbe_install 'symphony-xpod' "$SBE_VERS"
    else
      sbe_uninstall 'symphony-xpod'
    fi

  fi
}

function config_sfe_flag() {
  local KEY="$1"
  local DEFAULT_VAL="$2"
  local REPLACE_ME_TOKEN="$3"
  local VAL=''

  if [ ! "$KEY" == "N/A" ]
  then
    VAL=$($CURL_RETRY http://127.0.0.1:8500/v1/kv/salt/pillar/$POD_ENV/pods/$POD_NAME/$POD_NAME/$KEY | jq -r '.[0].Value' | base64 -d)
    if [ -z "$VAL" ]
    then
      VAL=$($CURL_RETRY http://127.0.0.1:8500/v1/kv/salt/pillar/$POD_ENV/pods/pod_defaults/pod_defaults/$KEY | jq -r '.[0].Value' | base64 -d)
    fi
  fi

  if [ "$VAL" == "True" -o "$VAL" == "False" ]
  then
    VAL="$(echo $VAL | tr '[:upper:]' '[:lower:]')"
  fi

  if [ -z "$VAL" ]
  then
    VAL="$DEFAULT_VAL"
  fi

  if [ ! -z "$VAL" ]
  then
    #grep -rl $REPLACE_ME_TOKEN . | xargs sed -i "s/$REPLACE_ME_TOKEN/$VAL/g"
    grep -rl $REPLACE_ME_TOKEN . | xargs sed -i "s|$REPLACE_ME_TOKEN|$VAL|g"
  fi
}

function sfe_config() {
  SFE_DIR='/data/tomcat/frontend'
  ELB_REGEX='https:\/\/'$VANITY_NAME'.'$DOMAIN

  if [ -d "$SFE_DIR" ]
  then
    cd $SFE_DIR
    config_sfe_flag 'content_export_user' "$CLIENT_SHORT-contentexport" 'REPLACE_ME_CONTENTEXPORT_USERNAME'
    config_sfe_flag 'sftp_host' "$VANITY_NAME-tools.$DOMAIN" 'REPLACE_ME_CONTENTEXPORT_SFTP_HOST'
    config_sfe_flag 'N/A' '22' 'REPLACE_ME_CONTENTEXPORT_SFTP_PORT'
    config_sfe_flag 'N/A' "$ELB_REGEX\/login\/sso\/initsso\?RelayState=testsso" 'REPLACE_ME_SSO_TEST_URL'
    config_sfe_flag 'N/A' "$ELB_REGEX" 'REPLACE_ME_SSO_ENTITY_ID_URL'
    config_sfe_flag 'N/A' "$ELB_REGEX\/login\/sso\/acs" 'REPLACE_ME_SSO_ACS_URL'
    config_sfe_flag 'N/A' "$CLIENT_SHORT" 'REPLACE_ME_COMPANY_ID'
    config_sfe_flag 'N/A' '\/client' 'REPLACE_ME_CLIENT_URL'
    config_sfe_flag 'N/A' 'https:\/\/symphony.com\/desktop-app-help\/index.html' 'REPLACE_ME_HELP_URL'
    config_sfe_flag 'N/A' '\/webcontroller' 'REPLACE_ME_WEBCONTROLLER_URL'
    config_sfe_flag 'N/A' '\/appstore' 'REPLACE_ME_APPSTORE_URL'
    config_sfe_flag 'N/A' '\/relay' 'REPLACE_ME_RELAY_URL'
    config_sfe_flag 'N/A' '\/admin-console' 'REPLACE_ME_ADMIN_URL'
    config_sfe_flag 'N/A' '\/login' 'REPLACE_ME_LOGIN_URL'
    config_sfe_flag 'pod_id' 'N/A' 'REPLACE_ME_POD_ID'
    config_sfe_flag 'public_pod' 'false' 'REPLACE_ME_PUBLIC_POD'
    config_sfe_flag 'enable_email_notifications' 'true' 'REPLACE_ME_ENABLE_EMAIL_NOTIFICATIONS'
    config_sfe_flag 'enable_self_serve' 'true' 'REPLACE_ME_ENABLE_SELF_SERVE'
    config_sfe_flag 'enable_shared_accounts' 'true' 'REPLACE_ME_ENABLE_SHARED_ACCOUNTS'
    config_sfe_flag 'enable_ib_exception_workflow' 'false' 'REPLACE_ME_ENABLE_IB_EXCEPTION_WORKFLOW'
    config_sfe_flag 'disable_crypto' 'false' 'REPLACE_ME_DISABLE_CRYPTO'
    config_sfe_flag 'sfe_default_theme' 'dark' 'REPLACE_ME_DEFAULT_THEME'
    config_sfe_flag 'addons_enable_regex' '["./bundles/default.json"]' 'REPLACE_ME_ADDONS_ENABLED'
    config_sfe_flag 'addons_regex' '["./bundles/default.json"]' 'REPLACE_ME_ADDONS'
    config_sfe_flag 'enable_applications' 'false' 'REPLACE_ME_ENABLE_APPLICATIONS'
    config_sfe_flag 'enable_presence_picker' 'true' 'REPLACE_ME_ENABLE_PRESENCE_PICKER'
    config_sfe_flag 'debug_intents' 'false' 'REPLACE_ME_DEBUG_INTENTS'
    config_sfe_flag 'exclude_messages_in_conversations_api' 'false' 'REPLACE_ME_EXCLUDE_MESSAGES_IN_CONVERSATIONS_API'
    config_sfe_flag 'xpod_search' 'false' 'REPLACE_ME_X_POD_SEARCH'
    config_sfe_flag 'enable_analytics' 'true' 'REPLACE_ME_ENABLE_ANALYTICS'
    config_sfe_flag 'enable_optimal_performance' 'false' 'REPLACE_ME_ENABLE_OPTIMAL_PERFORMANCE'
    config_sfe_flag 'enable_encrypted_media' 'true' 'REPLACE_ME_ENABLE_ENCRYPTED_MEDIA_FIELD'
    config_sfe_flag 'show_ib' 'true' 'REPLACE_ME_SHOW_IB'
    config_sfe_flag 'enable_read_only_chat' 'true' 'REPLACE_ME_ENABLE_READ_ONLY_CHAT'
    config_sfe_flag 'show_monitoring' 'true' 'REPLACE_ME_SHOW_MONITORING'
    config_sfe_flag 'enable_blast' 'true' 'REPLACE_ME_ENABLE_BLAST_MODULE'
    config_sfe_flag 'disable_inline_image' 'true' 'REPLACE_ME_DISABLE_INLINE_IMAGES'
    chown -R tomcat.tomcat $SFE_DIR
  fi
}

function setup_web_clients() {
  CNT=$(yum list installed | grep symphony-fe | wc -l)
  if [ $CNT -gt 0 ]
  then
    echo "Symphony Web Clients Installed: $CNT"
  else
    SFE_ADMIN_VERS=$(get_pillar_data 'sfe_admin_vers' '')
    SFE_LOGIN_VERS=$(get_pillar_data 'sfe_login_vers' '')
    SFE_CLIENT_VERS=$(get_pillar_data 'sfe_client_vers' '')
    sfe_install 'symphony-fe-admin' "$SFE_ADMIN_VERS"
    sfe_install 'symphony-fe-login' "$SFE_LOGIN_VERS"
    sfe_install 'symphony-fe-client' "$SFE_CLIENT_VERS"
  fi
}

function setup_flex_startup() {
  cat > /etc/systemd/system/sym-flex-startup.service <<END_OF_SYM_FLEX_STARTUP_SYSTEMD
[Unit]
Description=Symphony Flex Startup
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=root
Group=root
SyslogIdentifier=sym-flex-startup
LimitNOFILE=65535
ExecStart=/usr/sbin/startup_flex.sh run
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
END_OF_SYM_FLEX_STARTUP_SYSTEMD

  chmod 644 /etc/systemd/system/sym-flex-startup.service
  systemctl enable sym-flex-startup
  systemctl daemon-reload
}

function setup_symphony() {
  echo "setup_symphony..."
  setup_web_apps
  setup_web_clients
  sfe_config
}

function start_services() {
  echo "start_services..."
}

function start_symphony() {
  echo "starting tomcat..."
  touch /var/run/catalina.pid
  chown tomcat.tomcat /var/run/catalina.pid
  systemctl restart tomcat

  echo "starting nginx..."
  systemctl restart nginx
}

function init() {
  mkdir -p $OUT_DIR
  # init_ssl
  init_selinux
  init_dns
  init_cloud_provider
  init_os_patches
  init_pod
  init_vault
}

function clean_out() {
  rm -rf $OUT_DIR
}

function clean() {
  echo "cleaning..."
  systemctl stop tomcat
  systemctl stop nginx
  systemctl stop consul-template-nginx
  systemctl stop consul-template-tomcat
  systemctl stop consul

  yum erase -y "symphony-shared-*"
  yum erase -y "symphony-fe-*"
  yum erase -y "symphony-wenger-*"
  yum erase -y "symphony-xpod-*"

  yum erase -y tomcat nginx

  rm -f /etc/yum.repos.d/symphony_*.repo
  yum clean all

  rm -rf /data/*
  rm -rf /opt/consul
  rm -f /var/run/consul-template-*.pid

  rm -rf /etc/nginx
  rm -f /etc/systemd/system/consul-template*
  rm -f /etc/systemd/system/consul.*
  rm -f /etc/systemd/system/sym-flex-startup.*
  systemctl daemon-reload
}

function setup_yum_repos_min() {
  get_symphony_repo_login
  setup_services_repo
}

function setup_yum_repos() {
  get_symphony_repo_login
  setup_services_repo
  setup_consul
  setup_symphony_repo
}

function setup_prep_min() {
  setup_yum_repos_min
  setup_packages
  setup_volumes
  setup_services_prep
  setup_flex_startup
}

function setup_prep() {
  setup_yum_repos
  setup_packages
  setup_volumes
  setup_services_prep
  setup_web_apps
  setup_web_clients
  setup_flex_startup
}

function setup_run() {
  setup_yum_repos
  setup_packages
  setup_volumes
  setup_services
  setup_softhsm
  setup_symphony
  setup_flex_startup
}

function start() {
  start_services
  sleep 30
  start_symphony
}

function main() {
  init
  CMD="$(echo $1 | tr '[:upper:]' '[:lower:]')"
  if [ "$CMD" == 'prep' ]
  then
    setup_prep
  elif [ "$CMD" == 'prep-min' ]
  then
    setup_prep_min
  elif [ "$CMD" == 'clean' ]
  then
    clean
  elif [ "$CMD" == 'run' ]
  then
    setup_run
    start
  else
    usage
  fi
  clean_out
}

echo
echo "Symphony Flexible POD"
echo "---------------------"
echo
echo "starting..."
if [ $# -le 0 ]
then
  usage
else
  main $*
fi
echo
echo "stopping..."

