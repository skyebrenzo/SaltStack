#!/bin/bash

##############################################################################
# CONSUL VARIABLES:
#
#   NEEDED:
#     Key                   Path                                   Type
#     vanity_name:          /<ENV>/infra/<POD_NAME>/               [String]
#     image:                /<ENV>/customer/<POD_NAME>/retetion/   [String]
#
#   OPTIONAL:
#     Key                   Path                                   Default:
#     cluster:              /<ENV>/customer/<POD_NAME>/            <POD_NAME>
#     alb_name:             /<ENV>/customer/<POD_NAME>/            <POD_NAME>
#     soft_memory:          /<ENV>/customer/<POD_NAME>/retention/  500
#     paths:                /<ENV>/customer/<POD_NAME>/retetion/   ["/COMPONENT"]
#     health_check_paths:   /<ENV>/customer/<POD_NAME>/retetion/   ["/COMPONENT/HealthCheck"]
#
##############################################################################

set -e
ERROR=false

# Passed in parameters
#   1. POD_NAME  Ex. sym-jir1-dev-chat-glb-1
#   2. COMPONENT Ex. retention
if [ $# -ne 2 ]; then
    echo "Usage:   sh $0 <pod_name> <component>"
    echo "Example: sh $0 sym-jir1-dev-chat-glb-1 retention"
    exit 1
else
    POD_NAME="${1}"
    COMPONENT="${2}"
fi

# Retrieve value from consul. Parameters:
#   1. "infra" or "customer"
#   2. Key name
#   3. Default value
function get_value {
    HIERARCHY="${1}"
    KEY="${2}"
    DEFAULT="${3}"
    URL="http://${CONSUL_SERVER}/v1/kv/${ENV}/${HIERARCHY}/${POD_NAME}/${KEY}"
    curl -s ${URL} > /tmp/curl_output.json
    VALUE=$(jq -r '.[].Value' < /tmp/curl_output.json | base64 --decode)
    if [ -z "${VALUE}" ]
    then
        if [ -z "${DEFAULT}" ]; then
            echo "${KEY} is a required parameter and no value or default exist."
            ERROR=true
        else
            VALUE="${DEFAULT}"
        fi
    fi
    echo "${VALUE}"
}

ENV=$(echo "${1}" | cut -d'-' -f 3)

# Choose the right consul cluster based on the environment
case $ENV in
    "dev")
        CONSUL_SERVER=10.0.95.122:8500
        ;;
    "qa")
        CONSUL_SERVER=10.0.97.190:8500
        ;;
    *)
        CONSUL_SERVER=10.0.95.122:8500
        ;;
esac

# Pod Infra information
VANITY_NAME=$(get_value infra vanity_name)

# Pod Customer information
CLUSTER=$(get_value customer cluster "${POD_NAME}")
ALB_NAME=$(get_value customer alb_name "${POD_NAME}")
SOFT_MEMORY=$(get_value customer $COMPONENT/soft_memory 500)
IMAGE=$(get_value customer $COMPONENT/image)
# Should be able to infer these values and allow overide via consul
PATHS_DEFAULT="[\"/${COMPONENT}\"]"
PATHS=$(get_value customer $COMPONENT/paths ${PATHS_DEFAULT})
HC_PATHS_DEFAULT="[\"/${COMPONENT}/HealthCheck\"]"
HC_PATHS=$(get_value customer $COMPONENT/health_check_paths ${HC_PATHS_DEFAULT})

OUTPUT_FILE=/tmp/config_"${COMPONENT}".json

cat > "${OUTPUT_FILE}" << EOF
{
  "alb_name": "${ALB_NAME}",
  "cluster": "${CLUSTER}",
  "environment": [
    {
      "name": "POD_NAME",
      "value": "${POD_NAME}"
    },
    {
      "name": "INFRA_NAME",
      "value": "defaults"
    },
    {
      "name": "BOOTSTRAP_SERVICES",
      "value": "false"
    },
    {
      "name": "ENABLE_XPOD",
      "value": "false"
    },
    {
      "name": "UPGRADE_SERVICES",
      "value": "false"
    },
    {
      "name": "WARS_TO_DEPLOY",
      "value": "${COMPONENT}"
    }
  ],
  "feature_isolated": true,
  "health_check_paths": ${HC_PATHS},
  "host_name": "${VANITY_NAME}.symphony.com",
  "image": "${IMAGE}",
  "memory_reservation": "${SOFT_MEMORY}",
  "name": "${COMPONENT}",
  "paths_patters": ${PATHS},
  "ports": [
    8443
  ],
  "service_name": "${POD_NAME}-${COMPONENT}",
}
EOF


if [ $ERROR ]; then
    echo "Some required parameter is missing"
    cat "${OUTPUT_FILE}"
    exit 1
else
    # Run Lambda function to create ECS task and service
    aws lambda invoke \
    --invocation-type RequestResponse \
    --function-name application-creation \
    --region us-east-1 \
    --log-type Tail \
    --payload file://${OUTPUT_FILE} \
    --profile symphony-aws-"$ENV" \
    /tmp/config_symproxy_outputfile.txt
    
    exit 0
fi
