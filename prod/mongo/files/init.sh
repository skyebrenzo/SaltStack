#!/usr/bin/env bash

#set -x
set -e

usage() {
    printf "\n"
    printf "%s %s\n" "$0 USERNAME PASSWORD"
    printf "\n"

    printf "%10s %-16s %s\n" "" "USERNAME" "The username"
    printf "%10s %-16s %s\n" "" "PASSWORD" "The password"

    printf "\n"
}

MONGO_AUTH_DATABASE=${MONGO_AUTH_DATABASE:-admin}
MONGO_BIN_PATH="/opt/mongo/bin"
MONGO_PATH=${MONGO_BIN_PATH}"/mongo"
MONGO_DAEMON_PATH=${MONGO_BIN_PATH}"/mongod"
MONGO_DATA_PATH="/data/mongo/data"
USERS_JS="users.js"
TEMP_USERS_JS="users-temp.js"
USERNAME=$1
PASSWORD=$2
USERNAME_REPLACE_STRING="REPLACE_ME_WITH_USERNAME"
PASSWORD_REPLACE_STRING="REPLACE_ME_WITH_PASSWORD"

# Parse and check arguments
if [ $# -ne 2 ] || [ -z ${USERNAME} ] || [ -z ${PASSWORD} ]; then
    usage
    exit 1
fi

echo
echo 'Starting MongoDB initialization'
echo

echo "MongoDB authentication database: "${MONGO_AUTH_DATABASE}
echo "MongoDB data path: "${MONGO_DATA_PATH}
echo

# Prepare USERNAME and PASSWORD to avoid sed issues
# Replace '\' with '\\'
USERNAME=${USERNAME//'\'/'\\'}
PASSWORD=${PASSWORD//'\'/'\\'}
# Replace '/' with '\/'
USERNAME=${USERNAME//\//\\/}
PASSWORD=${PASSWORD//\//\\/}

# Edit users.js script and replace username and password accordingly
if [ ! -f ${USERS_JS} ]; then
    echo "File ${USERS_JS} does not exist"
    exit 1
fi
cp ${USERS_JS} ${TEMP_USERS_JS}
sed -i 's/'"${USERNAME_REPLACE_STRING}"'/'"${USERNAME}"'/g' "${TEMP_USERS_JS}"
sed -i 's/'"${PASSWORD_REPLACE_STRING}"'/'"${PASSWORD}"'/g' "${TEMP_USERS_JS}"

# Check if MongoDB daemon has started by trying to connect to MongoDB through the Mongo shell
MONGO=(${MONGO_PATH} --ssl --sslAllowInvalidCertificates --quiet)
if ! "${MONGO[@]}" 'admin' --eval 'quit(0)' &> /dev/null; then
    echo >&2
    echo >&2 'error: mongod does not appear to have started'
    echo >&2
    exit 1
fi

# Create roles
echo "Creating roles ..."
"${MONGO[@]}" "${MONGO_AUTH_DATABASE}" roles.js
echo "Done creating roles"
echo

# Create users
echo "Creating users ..."
"${MONGO[@]}" "${MONGO_AUTH_DATABASE}" ${TEMP_USERS_JS}
echo "Done creating users"
echo

# Delete temporary users file
rm ${TEMP_USERS_JS}

echo
echo "Finished MongoDB initialization"
echo