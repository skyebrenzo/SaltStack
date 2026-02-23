#!/usr/bin/env bash


if [ $# -lt 1 ];then
    echo "usage: $0 <args for regular_days-core_days-max_run_seconds>"
    echo
    exit 1
fi

IFS='-' read -ra ADDR <<< "$1"
regular_days=${ADDR[0]}
core_days=${ADDR[1]}
max_run_seconds=${ADDR[2]}

# check if pip package is installed
which pip  > /dev/null 2>&1
if [ $? -gt 0 ]; then
    echo " intalling pip"
    yum -y install python-pip
fi

#------------------------------------------------------------------------
# setup virtualenv,
#------------------------------------------------------------------------
# python package virtualenvwrapper should be pre-installed
export WORKON_HOME=~/venv

pip list 2> /dev/null |grep virtualenvwrapper
if [ $? -gt 0 ]; then
    pip -q install virtualenvwrapper
fi

# -----------------------------
# get saltenv value from grains
# -----------------------------

envs=(dev qa uat stage prod)
senv=`salt-call -l quiet grains.get env | grep 'local:' -A 1 | grep -v local | tr -d ' '`

if [[ " ${envs[@]} " =~ " ${senv} " ]]; then
    echo "saltenv is "$senv
else
    echo "invalid saltenv: "$senv
    exit 1
fi

# download purge_elasticsearch.py

if [ ! -d "/data/bin" ]; then
   echo " directory /data/bin does not exists, exiting the program ... "
   exit 1
fi

cpret=`salt-call -l quiet cp.get_file salt://elk/files/purge/purge_elasticsearch.py /data/bin/purge_elasticsearch.py saltenv=$senv`

echo $cpret |grep False > /dev/null
if [ $? -eq 0 ];then
    echo " failed to fetch file purge_elasticsearch.py: "$cpret
    exit 1
fi

VENVWRAPPER_ROOT=$(which virtualenvwrapper.sh)
source $VENVWRAPPER_ROOT

virtname='purge_logs'
lsvirtualenv | grep $virtname

if [ $? -gt 0 ];then
   echo "create virtualenv: $virname"
   mkvirtualenv $virtname > /dev/null 2>&1
fi
workon $virtname

pip list | grep requests > /dev/null
if [ $? -gt 0 ];then
   echo "pip install requests ..."
   yes | pip install requests > /dev/null 2>&1
fi

python /data/bin/purge_elasticsearch.py -r $regular_days -c $core_days -m $max_run_seconds
deactivate
exit $ret

