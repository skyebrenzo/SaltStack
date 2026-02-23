#!/bin/bash

################################################################################################
# CONSUL VARIABLES:
#
#   NEEDED:
#     Key                   Path                                      Type
#     vanity_name:          /<ENV>/infra/<POD_NAME>/                  String
#     image:                /<ENV>/customer/<POD_NAME>/<COMPONENT>/   String
#     ports:                /<ENV>/customer/<POD_NAME>/<COMPONENT>/   [Int]
#
#   OPTIONAL:
#     Key                   Path                                      Default:
#     cluster:              /<ENV>/customer/<POD_NAME>/               mt-<ENV>-ause1
#     alb_name:             /<ENV>/customer/<POD_NAME>/               mt-<ENV>-ause1-lb0
#     soft_memory:          /<ENV>/customer/<POD_NAME>/<COMPONENT>/   500
#     paths:                /<ENV>/customer/<POD_NAME>/<COMPONENT>/   ["/COMPONENT"]
#     health_check_paths:   /<ENV>/customer/<POD_NAME>/<COMPONENT>/   ["/COMPONENT/HealthCheck"]
#
################################################################################################

# Passed in parameters
#   1. POD_NAME      Ex. sym-jir1-dev-chat-glb-1
#   2. COMPONENT     Ex. retention
#   3. USE_ALB       Ex. true
#   4. [CONSUL_PATH] Ex. dlp
if [[ $# -lt 3 || $# -gt 4 ]]; then
    echo "Usage:   sh $0 <pod_name> <component> <use_alb> [<consul_path>]"
    echo "Example: sh $0 sym-jir1-dev-chat-glb-1 api true dlp"
    echo "Example: sh $0 sym-jir1-dev-chat-glb-1 events-listener true dlp"
    echo "Example: sh $0 sym-jir1-dev-chat-glb-1 symproxy false dlp"
    echo "Example: sh $0 sym-jir1-dev-chat-glb-1 nginx-clojure true dlp"
    exit 1
else
    POD_NAME="${1}"
    COMPONENT="${2}"
    USE_ALB="${3}"
    CONSUL_PATH="${4}"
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
        #CONSUL_SERVER=http://sym-infra-dev-consul.symphony.com:8500
        ;;
    "qa")
        CONSUL_SERVER=10.0.97.190:8500
        ;;
    *)
        CONSUL_SERVER=10.0.95.122:8500
        ;;
esac

POD_NAME_SHORT=$(echo "${POD_NAME}" | cut -d'-' -f1,2)
SERVICE_NAME="${POD_NAME_SHORT}-${CONSUL_PATH}${COMPONENT}"

# Pod Infra information
VANITY_NAME=$(get_value infra vanity_name)

# Pod Customer information
IMAGE=$(get_value customer $CONSUL_PATH/$COMPONENT/image)
PORTS=$(get_value customer $CONSUL_PATH/$COMPONENT/ports)
# Should be able to infer these values and allow overide via consul
CLUSTER=$(get_value customer cluster "mt-${ENV}-ause1")
ALB_NAME=$(get_value customer alb_name "mt-${ENV}-ause1-lb0")
SOFT_MEMORY=$(get_value customer $CONSUL_PATH/$COMPONENT/soft_memory 500)
PATHS_DEFAULT="[\"/${COMPONENT}\"]"
PATHS=$(get_value customer $CONSUL_PATH/$COMPONENT/paths ${PATHS_DEFAULT})
HC_PATHS_DEFAULT="[\"/${COMPONENT}/HealthCheck\"]"
HC_PATHS=$(get_value customer $CONSUL_PATH/$COMPONENT/health_check_paths ${HC_PATHS_DEFAULT})

OUTPUT_FILE=/tmp/config_"${COMPONENT}".json

cat > "${OUTPUT_FILE}" << EOF
{
  "cluster": "${CLUSTER}",
  "environment": [
    {
      "name": "CONSUL_SERVER",
      "value": "${CONSUL_SERVER}"
    },
    {
      "name": "SYM_ENV",
      "value": "${ENV}"
    },
    {
      "name": "POD_NAME",
      "value": "${POD_NAME}"
    },
    {
      "name": "INFRA_NAME",
      "value": "${POD_NAME}"
    }
  ],
  "feature_isolated": true,
  "image": "${IMAGE}",
  "memory_reservation": ${SOFT_MEMORY},
  "name": "${COMPONENT}",
  "ports": ${PORTS},
EOF
if [ ${USE_ALB} == "true" ]; then
cat >> "${OUTPUT_FILE}" << EOF
  "service_name": "${SERVICE_NAME}",
  "alb_name": "${ALB_NAME}",
  "health_check_paths": ${HC_PATHS},
  "host_name": "${VANITY_NAME}.symphony.com",
  "path_patterns": ${PATHS}
}
EOF
elif [ ${USE_ALB} == "false" ]; then
cat >> "${OUTPUT_FILE}" << EOF
  "service_name": "${SERVICE_NAME}"
}
EOF
fi

case $ENV in
    "dev" | "qa")
        PROFILE="symphony-aws-${ENV}"
        ;;
    "stage")
        PROFILE="symphony-aws-stage"
        ;;
    "uat" | "prod")
        PROFILE="symphony-aws-infra"
        ;;
    *)
        PROFILE="symphony-aws-dev"
        ;;
esac

# Run Lambda function to create ECS task and service
aws lambda invoke \
--invocation-type RequestResponse \
--function-name service-deploy \
--region us-east-1 \
--log-type Tail \
--payload file://${OUTPUT_FILE} \
--profile "${PROFILE}" \
/tmp/config_${COMPONENT}_outputfile.txt

exit 0
