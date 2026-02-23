
#!/bin/sh
#to run
set -e
########################################################
#
#       Check for MBR Certificate
#
########################################################

ORIGIN="/opt/filevault/"
TIMEOUT="timeout -k 10s 5s"
RCLONE="/usr/bin/rclone"
RET=0
BASEPATH="/data/salt/_a_binaries/certs/webrtc"
ARGS=`getopt -o "p:v:e:" -l "pod_host:,vanity:,environment:" -n "$0" -- "$@"`

function usage {
        echo "Usage: $0 --pod-host logical_pod_name [--vanity vanity_name] [--env deployment environment]"
        exit
}


function start {
        VANITY_CRT="${PODHOST}_mbr.key"
        VANITY="${VANITY}"
        ORIGIN_PATH="${ORIGIN}/${ENV}/${PODHOST}-mbr-key.txt"
        STORE="${BASEPATH}/${VANITY}"
        echo "Looking for certificates inside the MBR Store ${STORE##*/}"
        ${RCLONE} sync remote:RTC-MBR/${ENV^^} ${ORIGIN}/${ENV}
        if [ ! -f "${STORE}/${VANITY_CRT}" ]; then
            cp -p ${ORIGIN_PATH} ${STORE}/${VANITY_CRT} || echo "file missing"
        else
            echo "file exist for pod ${VANITY}"
            echo "Verifying chksum against origin file"
            PNEW= `md5sum ${ORIGIN_PATH}`
            POLD= `md5sum ${STORE}/${VANITY_CRT}`
            if [${PNEW} == ${POLD}]; then
              echo "files match nothing to do here"
            else
              echo "MBR cert from origin has changed, updating..."
              cp -p "${ORIGIN_PATH}" "${STORE}"/"${VANITY_CRT}"
            fi
        fi

        echo "Finished..."
        exit $RET
}

eval set -- "$ARGS"

while true
do
        case "$1" in
                -p|--pod_host)
                        if [ -n "$2" ]; then PODHOST="$2"; else echo "missing pod_host"; exit 1; fi
                        shift 2;;
                -v|--vanity)
                        if [ ! -n "$2" ]; then echo "vanity not found: $1 $2"; exit 1; else VANITY=$2; fi
                        shift 2;;
                -e|--env)
                        if [ -n "$2" ] && [[ $2 =~ ^[a-zA-z]+$ ]]; then ENV=$2; else echo "Invalid Environment"; exit 1; fi
                        shift 2;;
                --)
                        shift
                        break;;
        esac
done

if [ -n "$PODHOST" ]
then

        start
else
        usage
fi
