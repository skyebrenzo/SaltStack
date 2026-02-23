#!/bin/bash

# Script to start the performance-dashboard server
# @author: rsousa@daitangroup.com

# Jinja var import - flask port
{%
  from 'perfdashboard/files/vars.jinja' import
    mysql_cnx_string
    with context
%}

# utility function
exitOnFailure() {
  local exitCode=$1
  if [ $? != 0 ]; then
    echo "Last executed command failed. Please check."
    exit 1
  fi
}

# virtualenv
echo "Activating virtual environment..."
mkdir -vp ~/virtual-env
virtualenv ~/virtual-env
. ~/virtual-env/bin/activate

echo "Is virtual environment? "
python -c 'import sys; print sys.real_prefix' 2>/dev/null && INVENV="YES" || INVENV="NO"

echo "Virtual -> $INVENV"

echo "Exporting env vars..."
export MYSQL_DB_CONFIG="{{ mysql_cnx_string }}"

# remove pandas, because pandas itself is not needed for the dashboard
sed -i '/^pandas/d' base/requirements.txt

# dependencies
echo "Installing dependencies..."
pip install --upgrade -r base/requirements.txt
exitOnFailure $?

pip install --upgrade -r server/requirements.txt
exitOnFailure $?

pip install --upgrade -r db/requirements.txt
exitOnFailure $?

echo "Requirements installed successfully."

echo "Starting server on uwsgi ..."
nohup uwsgi --ini dashboard.ini &
exitOnFailure $?

SLEEP_TIME=5
echo "Waiting $SLEEP_TIME for flask to start..."

sleep 5

echo "Finished."

exit 0
