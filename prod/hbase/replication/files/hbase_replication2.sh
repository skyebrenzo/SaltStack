#! /bin/bash
####################################################################################################
# HBASE REPLICATION SCRIPT:
#
# DESCRIPTION:
# 1) Add replica cluster and enable replication
# 2) Enable replication to list of tables or all tables
# 3) Disable replication to list of tables or all tables
# 4) Copy existing data before enabling replication
# 5) Verify replication of list of tables or all tables( optional based on timestamps )
# 6) Remove replica cluster and disable replication
#
# NOTE:
# Run the script from the Hbase Source Cluster's node
#
# AUTHOR: srikanta.datta@symphony.com
####################################################################################################

print_usage()
{
cat << ...
Usage:
            HBASE REPLICATION SCRIPT
Run the script from the Source/Primary Hbase Cluster

$0 -r <dst_cluster_dns> [optional arguments]

Mandatory arguments:
--------------------

-r, --replica-cluster
                                DNS name of the destination (replica) HBase cluster.
                                For example:
                                -s dsthbcluster
                                --src-cluster=dsthbcluster

Mandatory Operation(any one operation out of the following is mandatory):
------------------------------------------------------------------------

-e, --enable
                                Add the replica cluster as a peer (If its not already added)
                                Enable replication of tables and its column families of a HBase cluster.
                                For example:
                                -e
                                --enable

-d, --disable
                                Disable replication of tables and its column families of a HBase cluster.
                                For example:
                                -d
                                --disable


-v, --verify
                                Verify replication of tables and its column families of source and replica HBase cluster.
                                For example:
                                -v
                                --verify

Optinal arguments:
------------------


-t, --table-list
                                ';' separated list of tables to be replicated.

                                For example: --table-list="table1;table2;table3"
                                By default - all hbase tables are replicated.

-cp, -copydata
                                This option is a switch which enables the migration of
                                existing data on the tables where replication gets enabled.

-h, --help
                                Display's usage information.

Sample Commands:
------------------

NOTE: sec-hbcluster is the FQDN of the replica/slave cluster.

1) To enable replication on all tables without migrating existing data:

   $0 -r sec-hbcluster --enable

2) To enable replication on tables specified (table1, table2 and table3) and also migrating the existing data, use following command:

   $0 --replica-cluster=sec-hbcluster --enable --table-list="table1;table2;table3" -cp

3) To disable replication on all tables, but do not un-configure replication settings and state:

   $0 -r sec-hbcluster --disable

4) To verify replication on all tables:

   $0 -r sec-hbcluster --verify

5) To verify replication of a particular table, for particular table
   $0 -r sec-hbcluster --verify -t=loadtesttool

6) To stop replication and un-configure replicaiton setup and settings
   $0 -r sec-hbcluster --stop-replication
...
exit 132
}

#------------------------------------------------------------------
# INITIALIZE PARAMETERS
#------------------------------------------------------------------

SRC_CLUSTER=
DST_CLUSTER=
TABLE_LIST=
MACHINE=
ENABLE_REPLICATION=
DISABLE_REPLICATION=
VERIFY_REPLICATION=
STOP_REPLICATION=
USE_IP=false
MIGRATE_EXISTING_DATA=false
CREATE_TABLE=false
HBASE_HOME="/opt/hbase"
OUTPUT_DIR="/tmp"
REPLICATION_ZNODE="/hbase"
STUNNEL_ZK_PORT=2181

# DECLARING MAPS OF TABLES AND THE TIMESTAMPS AT WHICH REPLICATION WAS ENABLED/DISABLED
declare -A ENABLE_TABLE_TS_MAP
declare -A DISABLE_TABLE_TS_MAP

#------------------------------------------------------------------
# PARSE AND PROCESS COMMAND LINE ARGUMENTS
#------------------------------------------------------------------

process_arguments()
{
	while :; do
		case $1 in
			-h|--help)
				print_usage
				exit
				;;

			-r|--replica-cluster)
				if [ -n "$2" ]; then
					DST_CLUSTER=$2
					shift
				else
					printf '[ERROR] -r or --replica-cluster requires non-empty DNS name of destination (replica) HBase cluster.' >&2
					print_usage
					exit 1
				fi
				;;

			--replica-cluster=?*)
				DST_CLUSTER=${1#*=}
				;;

			--replica-cluster=)
			# Handle the case where no argument is specified after '=' sign.
				printf '[ERROR] -r or --replica-cluster requires non-empty DNS name of destination (replica) HBase cluster.' >&2
				print_usage
				exit 1
				;;

			-t|--table-list)
				if [ -n "$2" ]
				then
					TABLE_LIST=$2
					shift
				else
					printf '[ERROR] -t or --table-list requires non-empty list of tables to be replicated.' >&2
					print_usage
					exit 1
				fi
				;;

			-t=?*|--table-list=?*)
				TABLE_LIST=${1#*=}
				;;

			-t=|--table-list=)
				# Handle the case where no argument is specified after '=' sign.
				printf '[ERROR] -t or --table-list requires non-empty list of tables to be replicated.' >&2
				print_usage
				exit 1
				;;

			-ip)
				USE_IP=true
				;;

			-cp|--copydata)
				MIGRATE_EXISTING_DATA=true
				;;

			-e|--enable)
				ENABLE_REPLICATION=true
				;;

			--enable_table_replication)
				ENABLE_TABLE_REPLICATION=true
				;;

			-c|--create)
                CREATE_TABLE=true
                ;;

			-d|--disable)
				DISABLE_REPLICATION=true
				;;

			-v|--verify)
				VERIFY_REPLICATION=true
                ;;

			-v=?*|--verify=?*)
				VERIFY_REPLICATION=${1#*=}
				;;

			--stop-replication)
				STOP_REPLICATION=true
                ;;

			--)
				shift
				break
				;;

			-?*)
				printf '[WARN] Ignoring unknown option: %s\n' "$1" >&2
				;;

			*)
			   # Breaking out of while loop as there are no more arguments left.
				break
		esac

		shift
	done

}

#------------------------------------------------------------------
# VALIDATE MANDATORY COMMAND LINE PARAMETERS
#------------------------------------------------------------------

validate_arguments()
{
	if [[ -z $DST_CLUSTER ]]
	then
		printf '[ERROR] Mandatory arguments missing.\n' >&2
		print_usage
		exit 1
	fi

	if [[ -z $ENABLE_REPLICATION ]] && [[ -z $DISABLE_REPLICATION ]] && [[ -z $VERIFY_REPLICATION ]] && [[ -z $STOP_REPLICATION ]]
	then
		printf '[ERROR] Mandatory arguments missing, run option.\n' >&2
		print_usage
		exit 1
	fi

	if [[ ! -z $ENABLE_REPLICATION ]] && [[ ! -z $DISABLE_REPLICATION ]]
	then
		printf '[ERROR] Conflicting options.\n' >&2
		print_usage
		exit 1
	fi

	if [[ ! -z $ENABLE_REPLICATION ]] && [[ ! -z $STOP_REPLICATION ]]
	then
		printf '[ERROR] Conflicting options.\n' >&2
		print_usage
		exit 1
	fi

	if [[ ! -z $MACHINE ]] && [[ $MACHINE != hn* ]]
	then
		printf '[ERROR] -m accepts only hn0 or hn1 as arguments.\n' >&2
		exit 1
	fi

	# MACHINE VALIDATION.
	#
	THIS_MACHINE=`hostname`

	if [[ $THIS_MACHINE != $MACHINE* ]]
	then
		printf '[ERROR] Not the correct machine to execute the script. Exiting!\n' >&2
		exit 1
	fi
}


#------------------------------------------------------------------
# SET ARRAY OF TABLES TO REPLICATE
#------------------------------------------------------------------

set_tables_to_replicate ()
{
	# IF USER PROVIDES A LIST OF TABLES TO REPLICATE, THEN USE THOSE.
	# OTHERWISE, REPLICATE ALL TABLES.
	#
	if [[ ! -z $TABLE_LIST ]]
	then
		TABLES_ARRAY=$(echo $TABLE_LIST | sed -e 's/;/ /g')
	else
        echo "list" | $HBASE_HOME/bin/hbase shell > $OUTPUT_DIR/tableListSummary.txt
		TABLES_ARRAY=$(tail -1 $OUTPUT_DIR/tableListSummary.txt | tr -d "[]" | tr -d '"' | sed 's/,//g')
	fi

}

#------------------------------------------------------------------
# ENABLE REPLICATION
#------------------------------------------------------------------

enable_tables_replication ()
{
echo "[INFO] Enabling replication:"
#Separate tables by commas and iterate to perform alter replication scope commands.
for table in $TABLES_ARRAY
do
    echo "[INFO] Attempting to enable replication for table $table."
    COL_FAMILIES=$(echo "describe '$table'" | $HBASE_HOME/bin/hbase shell | awk -F'=' '{print $2}' | awk -F ',' '{print $1}'|awk -F '> ' '{print $2}' | awk /./)
    # enable replication for all column families
    for CF in $COL_FAMILIES
    do
        echo "[DEBUG]  Enabling replication for column family $CF."
        echo "alter '$table', {NAME => $CF, REPLICATION_SCOPE => '1'}" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out 2>&1
        CUR_TIMESTAMP=$(($(date +%s%N)/1000000))
        grep "ERROR:" /tmp/hbase.out > /dev/null 2>&1
        RESULT_VAL=$?
        if [ $RESULT_VAL -eq 0 ]
        then
            echo "[ERROR] Replication could not be enabled on table '$table' due to following error(s):"
            grep "ERROR:" /tmp/hbase.out  | sed -e 's/^/[ERROR] /g'
            exit 1
        else
            echo "[INFO] Replication enabled successfully on table '$table' at timestamp '$CUR_TIMESTAMP'"
            ENABLE_TABLE_TS_MAP[$table]=$CUR_TIMESTAMP
        fi
    done
done
}

#------------------------------------------------------------------
# DISABLE REPLICATION
#------------------------------------------------------------------

disable_tables_replication ()
{
echo "[INFO] Disabling replication:"
#Separate tables by commas and iterate to perform alter replication scope commands.
for table in $TABLES_ARRAY
do
    echo "[INFO] Attempting to disable replication for table $table."
    COL_FAMILIES=$(echo "describe '$table'" | $HBASE_HOME/bin/hbase shell | awk -F'=' '{print $2}' | awk -F ',' '{print $1}'|awk -F '> ' '{print $2}' | awk /./)
    # enable replication for all column families
    for CF in $COL_FAMILIES
    do
        echo "[DEBUG]  Disabling replication for column family $CF."
        echo "alter '$table', {NAME => $CF, REPLICATION_SCOPE => '0'}" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out 2>&1
        CUR_TIMESTAMP=$(($(date +%s%N)/1000000))
        grep "ERROR:" /tmp/hbase.out > /dev/null 2>&1
        RESULT_VAL=$?
        if [ $RESULT_VAL -eq 0 ]
        then
            echo "[ERROR] Replication could not be disabled on table '$table' due to following error(s):"
            grep "ERROR:" /tmp/hbase.out  | sed -e 's/^/[ERROR] /g'
            exit 1
        else
            echo "[INFO] Replication disabled successfully on table '$table' at timestamp '$CUR_TIMESTAMP'"
            DISABLE_TABLE_TS_MAP[$table]=$CUR_TIMESTAMP
        fi
    done
done
}

#------------------------------------------------------------------
# COPY TABLES PERFORM MIGRATION OF EXISTING DATA IF REQUESTED BY USER
#------------------------------------------------------------------

copy_tables ()
{
echo "[INFO] Copy tables:"
for table in $TABLES_ARRAY
do
    echo "[INFO] Attempting to copy table '$table' from source to replica."
    ftname="'$table'"
    echo "[DEBUG] formatted table name $ftname"
    ${HBASE_HOME}/bin/hbase org.apache.hadoop.hbase.mapreduce.CopyTable --starttime=1 --endtime=${ENABLE_TABLE_TS_MAP[$table]} --peer.adr=$DST_CLUSTER:$STUNNEL_ZK_PORT:$REPLICATION_ZNODE --new.name=$table $table  > /tmp/hbase.out 2>&1
    grep "ERROR:" /tmp/hbase.out > /dev/null 2>&1
    RESULT_VAL=$?
    if [ $RESULT_VAL -eq 0 ]
    then
        echo "[ERROR] Failed copying of table '$table' due to following error(s):"
        grep "ERROR:" /tmp/hbase.out  | sed -e 's/^/[ERROR] /g'
        exit 1
    else
        echo "[INFO] Successfully copied table '$table'"
    fi
done
}


#------------------------------------------------------------------
# VERIFY REPLICATION
#------------------------------------------------------------------

verify_replication ()
{
echo "[INFO] Verifying replication:"
CUR_TIMESTAMP=$(($(date +%s%N)/1000000))
PEER_ID=$(echo $DST_CLUSTER | sed -e 's/-/./g')
echo "[INFO] Total data in hbase cluster is :" $(/opt/hadoop/bin/hdfs dfs -du -s -h  /hbase/data/default)
for table in $TABLES_ARRAY
do
    echo "[INFO] Attempting to verify replication for table '$table' from source to replica."
    ftname="'$table'"
    # TODO: Verify replication only for past 60mins, make it configurable later.
    ${HBASE_HOME}/bin/hbase org.apache.hadoop.hbase.mapreduce.replication.VerifyReplication  --starttime=$(($(date -d  "60 minute ago" +%s%N)/1000000)) --endtime=$(($(date +%s%N)/1000000)) $PEER_ID $table > /tmp/hbase.out 2>&1
    grep -i 'BAD\|ERROR' /tmp/hbase.out > /dev/null 2>&1
    RESULT_VAL=$?
    if [ $RESULT_VAL -eq 0 ]
    then
        echo "[ERROR] Replication failed due to following error(s):"
        grep -i 'BAD\|ERROR' /tmp/hbase.out
        exit 1
    else
        echo "[INFO] Replication Successfully verified"
    fi
done
}

#------------------------------------------------------------------
#  ENABLE REPLICATION ON ALL DESIRED TABLES
#  This creates table and enables replication
#------------------------------------------------------------------

enable_tables_replication_table_method() {
for table in $TABLES_ARRAY
do

	echo "[INFO] Attempting to enable replication for table '$table'."

	# CREATE TABLE IN DEST CLUSTER AND ENABLE REPLICATION
	echo "enable_table_replication '$table'" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out 2>&1
	CUR_TIMESTAMP=$(($(date +%s%N)/1000000))

	# CHECK FOR ERRORS.
	grep "ERROR:" /tmp/hbase.out > /dev/null 2>&1

	RESULT_VAL=$?

	# VALIDATE WHETHER REPLICATION WAS ENABLED SUCCESSFULLY OR NOT.
	# INITIATE TRANSFER OF EXISTING DATA IF REPLICATION WAS SUCCESSFUL.
	#
	if [ $RESULT_VAL -eq 0 ]
	then
		echo "[ERROR] Replication could not be enabled on table '$table' due to following error(s):"
		grep "ERROR:" /tmp/hbase.out  | sed -e 's/^/[ERROR] /g'
		exit 1
	else
		echo "[INFO] Replication enabled successfully on table '$table' at timestamp '$CUR_TIMESTAMP'"
        ENABLE_TABLE_TS_MAP[$table]=$CUR_TIMESTAMP
	fi
done
}

#------------------------------------------------------------------
#  DISABLE REPLICATION ON ALL DESIRED TABLES
#------------------------------------------------------------------

disable_tables_replication_table_method() {
for table in $TABLES_ARRAY
do

	echo "[INFO] Attempting to disable replication for table '$table'."

	# CREATE TABLE IN DEST CLUSTER AND ENABLE REPLICATION
	#
    echo "disable_table_replication '$table'" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out 2>&1

	CUR_TIMESTAMP=$(($(date +%s%N)/1000000))

	# CHECK FOR ERRORS.
	#
	grep "ERROR:" /tmp/hbase.out > /dev/null 2>&1

	RESULT_VAL=$?

	# VALIDATE WHETHER REPLICATION WAS ENABLED SUCCESSFULLY OR NOT.
	# INITIATE TRANSFER OF EXISTING DATA IF REPLICATION WAS SUCCESSFUL.
	#
	if [ $RESULT_VAL -eq 0 ]
	then
		echo "[ERROR] Replication could not be disabled on table '$table' due to following error(s):"
		grep "ERROR:" /tmp/hbase.out  | sed -e 's/^/[ERROR] /g'
		exit 1
	else
		echo "[INFO] Replication disabled successfully on table '$table' at timestamp '$CUR_TIMESTAMP'"
	fi
done
}

#------------------------------------------------------------------
#  MAKE SURE REPLICA IS ADDED AND ENABLED
#------------------------------------------------------------------

verify_replica() {
echo "[INFO] Verify if replica cluster $DST_CLUSTER is added as peer"
echo "list_peers" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out  2>&1
PEER_ID=$(echo $DST_CLUSTER | sed -e 's/-/./g')
grep "$PEER_ID" /tmp/hbase.out > /dev/null 2>&1
RESULT_VAL=$?
if [ $RESULT_VAL -eq 0 ]
then
    echo "[DEBUG] Replica cluster $DST_CLUSTER is added as peer"
    grep "ENABLED" /tmp/hbase.out > /dev/null 2>&1
    CHECK_ENABLED=$?
    if [ $CHECK_ENABLED -ne 0 ]
    then
        echo "[DEBUG] Replica cluster $DST_CLUSTER is ENABLED"
        echo "enable_peer('$PEER_ID')" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
        # echo remove_peer "'$PEER_ID'" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
        RESULT_VAL=$?
        if [ $CHECK_ENABLED -ne 0 ]
        then
            echo "[ERROR] Error enabling peer $DST_CLUSTER"
            exit 1
        fi
    fi
else
    echo "[INFO] Adding replica cluster $DST_CLUSTER"
    echo add_peer "'$PEER_ID', '$DST_CLUSTER:$STUNNEL_ZK_PORT:/hbase'" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
    RESULT_VAL=$?
    if [ $CHECK_ENABLED -ne 0 ]
    then
        echo "[ERROR] Error adding replica $DST_CLUSTER"
        exit 1
    fi
fi

}

#------------------------------------------------------------------
#  DISABLE REPLICATION FROM TABLES, PEER LEVEL AND REMOVE PEER
#------------------------------------------------------------------

stop_replication() {
echo "[INFO] Verify if replica cluster $DST_CLUSTER is a peer"
echo "list_peers" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out  2>&1
PEER_ID=$(echo $DST_CLUSTER | sed -e 's/-/./g')
grep "$PEER_ID" /tmp/hbase.out > /dev/null 2>&1
RESULT_VAL=$?
grep "ENABLED" /tmp/hbase.out | grep "$PEER_ID" > /dev/null 2>&1
CHECK_ENABLED=$?
if [ $RESULT_VAL -eq 0 ]
then
    echo "[DEBUG] Disable replication from all tables"
    disable_tables_replication_table_methodgit
    if [ $CHECK_ENABLED -eq 0 ]
    then
        echo "[DEBUG] Disabling peer $DST_CLUSTER"
        echo "disable_peer('$PEER_ID')" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
        # echo remove_peer "'$PEER_ID'" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
        RESULT_VAL=$?
        if [ $RESULT_VAL -ne 0 ]
        then
            echo "[ERROR] Error disabling peer $DST_CLUSTER"
            exit 1
        fi
        echo "[DEBUG] Removing peer $DST_CLUSTER"
        echo "remove_peer('$PEER_ID')" | $HBASE_HOME/bin/hbase shell > /tmp/hbase.out
        RESULT_VAL=$?
        cat /tmp/hbase.out
        if [ $RESULT_VAL -ne 0 ]
        then
            echo "[ERROR] Error removing peer $DST_CLUSTER"
            exit 1
        fi
    fi
else
    echo "[INFO] Peer $DST_CLUSTER does not exist, so cant remove!"
    exit 1
fi

}

#------------------------------------------------------------------
#  MAIN
#------------------------------------------------------------------

start_time=`date +%s`
process_arguments $@

TABLES_ARRAY=()
set_tables_to_replicate


legacy_main() {

    validate_arguments

    if [[ $ENABLE_REPLICATION == true ]]
    then
        verify_replica
        if [[ $CREATE_TABLE == true ]]
        then
            # Create tables and enable replication
            enable_tables_replication_table_method
        else
            # Just enable replication for existing tables
            enable_tables_replication
        fi
    fi

    # MIGRATE THE EXISTING DATA IF USER WANTS TO.
    if [[ $MIGRATE_EXISTING_DATA == true ]]
    then
        copy_tables
    fi

    if [[ $DISABLE_REPLICATION == true ]]
    then
        #disable_tables_replication_table_method
        disable_tables_replication
    fi

    if [[ ! -z $VERIFY_REPLICATION ]]
    then
        verify_replication
    fi

    if [[ ! -z $STOP_REPLICATION ]]
    then
        stop_replication
    fi

}

if [[ $ENABLE_TABLE_REPLICATION == true ]]
then
    echo "enable_table_replication"
    enable_tables_replication

else
    legacy_main

fi

end_time=`date +%s`
echo "[INFO] execution time was `expr $end_time - $start_time` s."

