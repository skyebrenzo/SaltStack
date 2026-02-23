#!/bin/sh

# this script is intended to help determine which solr schema xml file should be active for a given copy of SBE
#
# example usage: ./find_solr_schema_for_version.sh room | grep 'found: ' | awk '{print $2}'

MIGRATION_FILES_DIR=../migration/

if [[ ! -d ${MIGRATION_FILES_DIR} ]]; then
    echo "ERROR: ${MIGRATION_FILES_DIR} not found.  Please ensure you are running this script from" \
        "the directory in which it resides.  The current working directory is $(pwd)."
    exit 1
fi

if [[ -z "${1}" ]]; then
    echo "ERROR: this script requires the first argument to be a solr collection name (e.g. room, socialmessage, etc)"
    exit 2
fi

if [[ ! -z "${2}" ]] && [[ ! -d "${2}" ]]; then
    echo "ERROR: the second argument to this script is optional, but if provided must be a path to" \
        "an existing directory to which the schema file will be copied if found"
    exit 3
fi

collection_name=${1}
schema_file=solr.${collection_name}.schema.xml
echo "looking for this version of sbe's ${schema_file} in ${MIGRATION_FILES_DIR}"

if [[ ! -z "${2}" ]]; then
    copy_to_dir=${2}
fi

current_best=

maybe_update_current_best() {
    current=$1
    if [[ -z "${current_best}" ]]; then
        current_best=${current}
#        echo "new current best: ${current_best}"
    else
        local current_as_num=`echo ${current} | tr '-' ' ' | awk '{ printf "%02d%02d%02d\n", $1 ,$2, $3 }'`
        local current_best_as_num=`echo ${current_best} | tr '-' ' ' | awk '{ printf "%02d%02d%02d\n", $1 ,$2, $3 }'`
#        echo "comparing current ${current_as_num} to current best ${current_best_as_num}..."
        if [ "${current_as_num}" -gt "${current_best_as_num}" ]
        then
            current_best=${current}
#            echo "new current best: ${current_best}"
        fi
    fi
}

check_for_schema() {
    if [[ -f ${MIGRATION_FILES_DIR}/${1}/${schema_file} ]]
    then
        maybe_update_current_best ${1}
    fi
}

ls  ${MIGRATION_FILES_DIR} | grep "[0-9]\{1,\}-[0-9]\{1,\}-[0-9]\{1,\}" \
  | ( while read line ; do check_for_schema $line ; done
    if [[ "${current_best}" ]]; then
        echo "found: ${current_best}/${schema_file}"
        if [[ ! -z "${copy_to_dir}" ]]; then
            echo "copying ${schema_file} to ${copy_to_dir}/schema.xml"
            cp ${MIGRATION_FILES_DIR}${current_best}/${schema_file} ${copy_to_dir}/schema.xml \
                && chmod 644 ${copy_to_dir}/schema.xml
        fi
    fi )




