#!/usr/bin/env bash

root_dir='/var/log/notifications/'

function usage() {
    echo "   usage: $0 <targeting_pattern> [days to keep regular files |60] [days to keep core files |60] [max number of seconds for waiting|300]"
    echo 
}

function isNumber() {
   var=$1
   re='^[0-9]+$'
   if ! [[ $var =~ $re ]]; then
      echo "$var is not number"
      usage
      return 1
   else
      return 0
   fi
}

#-----------------------------------------------------
# Verify logstash service is up by....checking that there
# is a process listening on port 9200
#-----------------------------------------------------

function isElkClosed() {
    elk_host=$1".symphony.com"
    echo '' | nc -t -w2 -v $elk_host 9200 2> /dev/null 
    return $?
}

function check_async_process() {

    running_ids=$1
    WAITSEC=4
   
    # size of associative array 
    while [ ${#running_ids[@]} -gt 0 ]
    do
        for pod in "${!running_ids[@]}"; 
        do    
            # skip element of '0' 
            if [ $pod == 0 ]; 
            then
                unset running_ids[$pod] 
                continue
            fi
            pod_dir=$root_dir$sub_dir/$pod
            check_ret=`salt-run -l quiet jobs.lookup_jid ${running_ids[$pod]} --out=pprint  2>&1 `
            if [ "${check_ret}" == "{}" ]
            then
                echo "  - remote purging job ${running_ids[$pod]} is still running on: $pod"
                END=$(date +%s);
                HASRUN=$((END-START))
                echo "   - the task has been running: "$HASRUN"s"
                if [ $HASRUN -gt $MAX_RUNNING ]
                then
                    msg="- the purging has been running on $pod for $MAX_RUNNING, force to quit ..."
                    echo $msg
                    content="$content${NEWLINE}$msg${NEWLINE}"
                    check_process_ret=`salt $pod cmd.run 'ps aux |grep purge_elasticsearch' | grep -v grep`
                    echo 
                    echo "$check_process_ret"
                    content="$content${NEWLINE}$check_process_ret${NEWLINE}"
                    unset running_ids[$pod]
                fi
                continue
            fi

            #hadndle returned job
            echo
            echo "purge return for ${running_ids[$pod]}:"
            unset running_ids[$pod]
            retcode=`echo "$check_ret" | egrep 'retcode' | awk -F':' '{ print $2 }' | tr -s ',' ' '`
            if [ -z ${retcode:+x} ]
            then
                msg="Warning ! exception occurred with $pod:"
                echo $msg 
                echo $check_ret
                content="$content${NEWLINE}$msg${NEWLINE}$check_ret${NEWLINE}"
                continue
            fi

            if [ $retcode -ne 0 ]; then
                msg="warning ! return code is not zero ... "
                echo $msg 
                echo $check_ret
                content="$content${NEWLINE}$msg${NEWLINE}$check_ret${NEWLINE}"
                continue
            fi

            msg="   - completed log purging for: $pod"
            echo $msg
            content="$content${NEWLINE}$msg${NEWLINE}"

            # initialize output for this the completed pod
            for index in $indices; do
                pkg_deletion[$index]=0
            done

            retcontent=$(echo "$check_ret" |grep stdout)
            msg="  -- purge summary for $pod ---"
            echo $retcontent 
            echo 
            if [[ ${retcontent} == *"failed"* ]];then
               content="$content${NEWLINE}$retcontent"
            else
               IFS='&' read -a myarray <<< "$retcontent"
               content="$content${NEWLINE}$msg"
               for couple in "${myarray[@]}";do
                   pairline=`echo $couple | grep '@' > /dev/null `
                   if [ $? == 0 ];then
                       IFS='@' read -a arr  <<< "$couple"
                       pkg_deletion[${arr[1]}]=${arr[0]}
                       msg="    ${arr[0]} deletion from ${arr[1]}"
                       echo $msg
                       content="$content${NEWLINE}$msg"
                   fi
               done
            fi
            content="$content${NEWLINE}"
            date_file=`date +"%Y_%m_%d_%H_%M_%S"`
        done
        sleep $WAITSEC
    done
}

function touch_dir() {
    pod=$1
    pod_dir=$root_dir$sub_dir/$pod
    if [ ! -d $pod_dir ]; then
        mkdir -p $pod_dir
    fi
}

# ------------------------
# start the main program
# ------------------------

declare -A CLUSTER_POD_TO_ELK_HOST_MAPPING=(
   [blk-na-prod-chat-glb-2]='blk-na-prod-ause1-elk1'
   [gs-na-prod-chat-glb-4]='gs-na-prod-chat-glb-4-ause1-elk1'
   [citi-na-prod-chat-glb-3]='citi-na-prod-ause1-solr1'
   [jpm-na-prod-chat-glb-2]='jpm-na-prod-chat-glb-2-ause1-elk1'
   [hsbc-na-prod-chat-glb-2]='hsbc-na-prod-chat-glb-2-ause1-elk1'
   [nmr-na-prod-chat-glb-2]='nmr-na-prod-chat-glb-2-ause1-elk1'
)

declare -A CLUSTER_POD_HANDLED_YET=(
   [blk-na-prod]=false
   [gs-na-prod]=false
   [citi-na-prod]=false
   [jpm-na-prod]=false
   [hsbc-na-prod]=false
   [nmr-na-prod]=false
)

salt_master=`hostname | sed 's/.symphony.com//'`

declare -a cluster_elk_hosts
declare -a cluster_pod_list

if [ ! -f /etc/salt/master ]; then
   echo " you must run the program from salt-master! "
   exit 1
fi

if [ $# -lt 1 ];then
   usage
   exit 1
else
    pattern=$1
fi

#validate $2 for days to keep regular files
regular_days=60
if [ $# -gt 1 ]; then
   if isNumber "$2" ; then
      regular_days=$2
   else
      exit 1
   fi
fi

# validate $3 for days to keep core files
core_days=60
if [ $# -gt 2 ]; then
   if isNumber "$3" ; then
      core_days=$3
   else
      exit 1
   fi
fi

# validate $4 for max waiting time
MAX_RUNNING=300 #seconds
if [ $# -gt 3 ]; then
   if isNumber "$4" ; then
      MAX_RUNNING=$4
   else
      exit 1
   fi
fi

msg_coredays=" $core_days (days) or older files will be purged for tomcat, catalina, xpod ... "
msg_cutdays=" $regular_days (days) or older files will be purged for all others ... "
msg_max_waiting=" the purging process will last up to: $MAX_RUNNING (seconds)"
echo 
start_time=(`date +"%m/%d/%Y_%H:%M:%S"`)
echo " -- started: $start_time"

workenv=''

START=$(date +%s);
if [ -z ${ENV_SALT:+x} ]
then
   ERROR_MSG="ENV_SALT is unset";
   echo $ERROR_MSG
   exit 1
else
   workenv=$ENV_SALT
fi

NEWLINE=$'\n'

p_content=" --- starting elasticsearch purging process at: $start_time"
p_content="$p_content${NEWLINE}"
p_content="$p_content${NEWLINE}$msg_coredays"
p_content="$p_content${NEWLINE}$msg_cutdays"
p_content="$p_content${NEWLINE}$msg_max_waiting"

content="${NEWLINE}"
# ------------------------------------------
# filter out pods which are all or aha3 nodes
# ------------------------------------------

#clean down minions first
salt-run --timeout=60 manage.down removekeys=True 2> /dev/null

targeted_instances_return=`salt "$pattern" --timeout=60 test.ping 2> /dev/null | egrep 'True' -B 1`

declare -a pods
declare -a targeted_instances=(`echo "$targeted_instances_return" | egrep ':$' | sort |tr -d '\n' | tr ':' ' '`)

for instance in ${targeted_instances[@]}
do
    if [[ $instance == gs-na-prod-* ]] || [[ $instance == citi-na-prod-* ]] || [[ $instance == blk-na-prod-* ]] || [[ $instance == jpm-na-prod-* ]] || [[ $instance == hsbc-na-prod-* ]] || [[ $instance == nmr-na-prod-* ]];
    then
        client_name=(`echo $instance | awk -F'-' '{ print $1"-"$2"-"$3}'`)
        if ! ${CLUSTER_POD_HANDLED_YET[$client_name]} 
        then
            echo "cluster pod name key: $client_name"
            CLUSTER_POD_HANDLED_YET[$client_name]=true
            pod_name=(`salt $instance grains.item pod_name | awk 'BEGIN{RS="";FS="\n"}{printf "%s\n",$4}'`)
            cluster_pod_list=("${cluster_pod_list[@]}" $pod_name)
            cluster_elk_hosts=("${cluster_elk_hosts[@]}" ${CLUSTER_POD_TO_ELK_HOST_MAPPING[$pod_name]})
        fi
    else 
        if [[ $instance == *-all ]] || [[ $instance == *-aha3 ]]
        then
            pods=("${pods[@]}" $instance)
        fi
    fi
done

echo "cluster elk hosts:"
echo ${cluster_elk_hosts[@]}

elk_instances=("${pods[@]}" "${cluster_elk_hosts[@]}")
updated_elk_instances=("${pods[@]}" "${cluster_elk_hosts[@]}")
num_elk_instances=${#elk_instances[@]}

if [[ -z $elk_instances ]]
then
    echo " Warning ! no elk instances is applied"
    exit 1
else
    content="$content${NEWLINE}"

    # sort the pods array
    sorted_elk_instances=( $(
        for el in "${elk_instances[@]}"
        do
            echo "$el"
        done | sort) )

    msg=" all targeted elk instances for purging:"
    content="$content${NEWLINE}$msg"
    for elk_instance in ${sorted_elk_instances[@]}
    do
        msg="  - $elk_instance"
        content="$content${NEWLINE}$msg"
    done
fi
echo "$content"

content="$content${NEWLINE}"
declare -A pkg_deletion

#-------------------------------------------------------------------------------------
# Create a 'touch' file on the file system that indicates when a script
# has started and stopped
# Example:
# /var/log/notifications/purge_elasticsearch_manager/<pod_name>2016_06_23_$time_start
# /var/log/notifications/purge_elasticsearch_manager/<pod_name>2016_06_23_$time_stop
#-------------------------------------------------------------------------------------

xpath=$0
xbase=${xpath##*/}
sub_dir=${xbase%.*}

pod_dir=''
declare -a processed_pods=()
declare -a unprocessed_pods=()
declare -a cluster_handled_pods=()

# -----------------------------------------------------------
# invoke elasticserach purge call onto each pod - async mode
# and retrieve its job id for further status checking
# -----------------------------------------------------------

pods=( "${elk_instances[@]}" )

while [ ${#pods[@]} -gt 0 ]
do
    echo 
    echo " -- processing this sub-group of elk instances:" 
    exitfor=0
    declare -A running_ids=()
    for i in {0..2}
    do
        pod=${pods[0]}
        echo "  - $pod"

        # when no element in the array, exit out of while loop
        if [ ${#pod[0]} -eq 0 ]; then
            exitfor=1
            break
        fi

        # remove the pod from pods array
        unset pods[0]
        pods=( "${pods[@]}" )

        isElkClosed "$pod"
        if [ $? -gt 0 ]; then
            msg="      port 9200 at $pod is closed, cannot proceed to purging"
            unprocessed_pods+=($pod)
            echo $msg
            content="$content${NEWLINE}$msg${NEWLINE}"
            continue
        fi
  
        date_file=`date +"%Y_%m_%d_%H_%M_%S"`
        touch_dir $pod
        touch "$pod_dir/$date_file""_start"

        argstr="$regular_days-$core_days-$MAX_RUNNING"

        #ensure /data/bin directory exist, otherwise create it
        create_dir=`salt $pod file.makedirs /data/bin/`

        job_id=`salt $pod cmd.script salt://elk/files/purge/purge_elasticsearch.sh $argstr saltenv=$workenv cwd=/data/bin --async | cut -d':' -f2`
        re='^[0-9 ]'
        if ! [[ $job_id =~ $re ]] ; then
            msg="salt call returned invalid job_id: [$job_id] from $mapped_pod"
            echo $msg
            content="$content${NEWLINE}$msg"
            unprocessed_pods+=($pod)
            continue
        else
            echo "   job_id: $job_id"
            running_ids[$pod]=$job_id
            # mark the pod as processed
            processed_pods+=($pod)
        fi
    done

    # check and wait till the completion of  processing of current group of pods 
    check_async_process $running_ids
    echo "completed processing current sub-group"

    if [ $exitfor -eq 1 ]; then
        break
    fi
    sleep 2
done

should_purging_pods=()
echo

num_should_purging_pods=${#elk_instances[@]}
start_msg=" - number of pods to be purged: $num_should_purging_pods"
echo $start_msg
p_content="${NEWLINE}$p_content${NEWLINE}$start_msg"

num_processed_pods=${#processed_pods[@]}
num_unprocessed_pods=${#unprocessed_pods[@]}

end_msg=" - number of pods that have been purged: $num_processed_pods"
echo $end_msg
p_content="$p_content${NEWLINE}${NEWLINE}$end_msg${NEWLINE}"

end_msg=" - number of pods that failed purging: ${#unprocessed_pods[@]}"
echo $end_msg
p_content="$p_content${NEWLINE}${NEWLINE}$end_msg${NEWLINE}"

un_processed=''
for elk_instance in ${unprocessed_pods[@]}
do
    msg="  - $elk_instance"
    un_processed="$un_processed${NEWLINE}$msg"
done
p_content="$p_content${NEWLINE}${NEWLINE}$un_processed${NEWLINE}"

# ---------------------------------------
# check through each job running stateus 
# after 3 sec
# ---------------------------------------

end_time=(`date +"%m/%d/%Y_%H:%M:%S"`)
end_tag=" -- stopped at: $end_time"
echo $end_tag
p_content="$p_content${NEWLINE}$end_tag"
p_content="$p_content${NEWLINE}$content"

# --------------------------
# prepare to send email out
# --------------------------

MAIL_TEXT="$p_content"
   
SENDER=no-reply
RECEIVER='symphony-engservices@symphony.com'
SERVER_NAME='smtp.sendgrid.net'
SUBJECT="ES ElasticSearch Purging update for $workenv from `hostname` - $num_should_purging_pods:$num_unprocessed_pods"
MAIL_TXT="Subject: $SUBJECT\nFrom: $SENDER\nTo: $RECEIVER\n\n$MAIL_TEXT"

echo -e "$MAIL_TXT" | /sbin/sendmail -t
echo
if [ ! $? == 0 ];then
   echo " failed to send email out ... "
else
   echo "successfully sent out email ... "
   echo
fi
exit $?
