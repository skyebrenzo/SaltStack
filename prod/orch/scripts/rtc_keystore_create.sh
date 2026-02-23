
#!/bin/sh
#to run
########################################################
#
#       Check certificates inside a java keystore
#
########################################################
TIMEOUT="timeout -k 10s 5s "
KEYTOOL="$TIMEOUT /usr/java/latest/bin/keytool"
RET=0
BASEPATH="/data/salt/_a_binaries/certs/webrtc"
ARGS=`getopt -o "p:k:t:" -l "password:,keystore:,typeshift:" -n "$0" -- "$@"`

function usage {
        echo "Usage: $0 --keystore <keystore> [--password <password>] [--typeshift <set 1 for existing onprem, 0 for new onprem>]"
        exit
}

function verify {

        $KEYTOOL -list -v -keystore "$KEYSTORE" -storepass $PASSWORD | grep Alias | awk '{print $3}' | while read ALIAS
        do
                #Iterate through all the certificate alias
                EXPIRACY=`$KEYTOOL -list -keystore "$KEYSTORE" -storepass $PASSWORD -alias $ALIAS | grep Valid`
                UNTIL=`$KEYTOOL -list -keystore "$KEYSTORE" -storepass  $PASSWORD -alias $ALIAS | grep Valid | perl -ne 'if(/until: (.*?)\n/) { print "$1\n"; }'`
                THRESHOLD_IN_DAYS=30
                UNTIL_SECONDS=`date -d "$UNTIL" +%s`
                THRESHOLD=$(($CURRENT + ($THRESHOLD_IN_DAYS*24*60*60)))
                DATE=$((`date +%s` / 3600/24))
                REMAINING_DAYS=$(($UNTIL_SECONDS - $DATE))

                echo $UNTIL_SECONDS $THRESHOLD $REMAINING_DAYS
                if [ "$THRESHOLD" -le $UNTIL_SECONDS ]; then
                        echo "[OK]      Certificate $ALIAS expires in $UNTIL ($REMAINING_DAYS day(s) remaining)."
                else
                        echo "[WARNING] Certificate $ALIAS expires in '$UNTIL' ($REMAINING_DAYS day(s) remaining)."
                        RET=1
                fi
        done
        echo "Finished..."
        exit $RET
}

function append {
        CURRENT=`date +%s`
        VANITY_CRT="${KEYNAME}_webrtc.crt"
        VANITY="${KEYNAME}"
        KEYSTORE="${BASEPATH}/${KEYNAME}_webrtc.keystore"


        echo "Looking for certificates inside the keystore $(basename $KEYSTORE) creating deployment format..."

        $KEYTOOL -list -v -keystore "$KEYSTORE" -storepass $PASSWORD 2>&1 > /dev/null
        if [ $? -gt 0 ]; then echo "Error opening the keystore."; exit 1; fi
        mkdir -p "$BASEPATH/$VANITY"
        pushd "$BASEPATH/$VANITY"
        $KEYTOOL -export -noprompt -keystore "$KEYSTORE" -storepass "$PASSWORD" -alias rtc -file "$VANITY_CRT"
        openssl x509 -inform der -in $VANITY_CRT -pubkey -noout > ${VANITY}_webrtc
        echo "$(crop ${VANITY}_webrtc)" > ${VANITY}_webrtc.pem
        popd;
        verify

}
function start {
        VANITY_CRT="${KEYNAME}_webrtc.crt"
        VANITY="${KEYNAME}"
        KEYSTORE="${BASEPATH}/${KEYNAME}_webrtc.keystore"
        echo "Looking for certificates inside the keystore $(basename $KEYSTORE)"

        $KEYTOOL -list -v -keystore "$KEYSTORE" -storepass $PASSWORD 2>&1 > /dev/null
        if [ $? -gt 0 ]; then
            echo "No RTC Keystore found...creating"
            $KEYTOOL -noprompt -genkey -v -keystore "$KEYSTORE" -alias rtc -keysize 2048 -validity 10000 -keyalg RSA -storepass "$PASSWORD" -keypass "$PASSWORD" -dname "CN=SymphonyRTC, OU=RTC, O=Symphony, L=New York, S=NY, C=US"
            echo "Making pod_public in $BASEPATH/$VANITY"
            mkdir -p "$BASEPATH/$VANITY"
            pushd "$BASEPATH/$VANITY"
            $KEYTOOL -export -noprompt -keystore "$KEYSTORE" -storepass "$PASSWORD" -alias rtc -file "$VANITY_CRT"
            openssl x509 -inform der -in $VANITY_CRT -pubkey -noout > ${VANITY}_webrtc
            echo "$(crop ${VANITY}_webrtc)" > ${VANITY}_webrtc.pem
            popd;

            fi

        $KEYTOOL -list -v -keystore "$KEYSTORE" -storepass $PASSWORD | grep Alias | awk '{print $3}' | while read ALIAS
        do
                #Iterate through all the certificate alias
                EXPIRACY=`$KEYTOOL -list -keystore "$KEYSTORE" -storepass $PASSWORD -alias $ALIAS | grep Valid`
                UNTIL=`$KEYTOOL -list -keystore "$KEYSTORE" -storepass  $PASSWORD -alias $ALIAS | grep Valid | perl -ne 'if(/until: (.*?)\n/) { print "$1\n"; }'`
                THRESHOLD_IN_DAYS=30
                UNTIL_SECONDS=`date -d "$UNTIL" +%s`
                THRESHOLD=$(($CURRENT + ($THRESHOLD_IN_DAYS*24*60*60)))
                DATE=$((`date +%s` / 3600/24))
                REMAINING_DAYS=$(($UNTIL_SECONDS - $DATE))

                echo $UNTIL_SECONDS $THRESHOLD $REMAINING_DAYS
                if [ "$THRESHOLD" -le $UNTIL_SECONDS ]; then
                        echo "[OK]      Certificate $ALIAS expires in $UNTIL ($REMAINING_DAYS day(s) remaining)."
                else
                        echo "[WARNING] Certificate $ALIAS expires in '$UNTIL' ($REMAINING_DAYS day(s) remaining)."
                        RET=1
                fi

        done
        echo "Finished..."
        exit $RET
}
function crop {
        local f=$1
        grep -v -e "^---.*---$"  ${f} | tr -d '\n'
}

eval set -- "$ARGS"

while true
do
        case "$1" in
                -p|--password)
                        if [ -n "$2" ]; then PASSWORD="$2"; else echo "Invalid password"; exit 1; fi
                        shift 2;;
                -k|--keystore)
                        if [ ! -n "$2" ]; then echo "Keystore not found: $1 $2"; exit 1; else KEYNAME=$2; fi
                        shift 2;;
                -t|--typeshift)
                        if [ -n "$2" ] && [[ $2 =~ ^[0-9]+$ ]]; then DEPLOY_TYPE=$2; else echo "Invalid deploy_type"; exit 1; fi
                        shift 2;;
                --)
                        shift
                        break;;
        esac
done

if [ -n "$KEYNAME" ]
then
    if [ "$DEPLOY_TYPE" -gt 0 ]
    then
      append;
    else
      start
    fi
else
    usage
fi
