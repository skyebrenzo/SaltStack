#!/usr/bin/env bash
# ----------------------------------------------------------------------------
# Copyright (C) 2017
# Symphony Communication Services LLC
# All Rights Reserved
# ----------------------------------------------------------------------------
# The information contained herein is proprietary and confidential, and may not
# be duplicated or redistributed in any form without express written consent of
# Symphony Communication Services LLC
# -----------------------------------------------------------------------------

AGENT_REGEX="\{\"podConnectivity\":true,\"keyManagerConnectivity\":true.*\}"
SESSION_REGEX="\{\"name\":\"sessionToken\",\"token\":\"\w|\d+\"\}"
KEY_REGEX="\{\"name\":\"keyManagerToken\",\"token\":\"\w|\d+\"\}"

##
# Displays help text on how to use this script.
#
function help {
    echo
    echo "This script checks Integration Bridge connectivity with Agent, Key Manager and Session Manager."
    echo "The cert and key for a user must be provided as input, as well as the Agent, Key Manager and Session Manager endpoints."
    echo
    echo "Usage: check_connectivity.sh"
    echo "          [-h|--help]"
    echo "          --user-session username"
    echo "          --certificate certificate-file"
    echo "          --private-key private-key-file"
    echo "          --key-manager-host km-host"
    echo "          --key-manager-port km-port"
    echo "          --session-manager-host sm-host"
    echo "          --session-manager-port sm-port"
    echo "          --agent-host agent-host"
    echo "          --agent-port agent-port"
    echo
    echo "Arguments:"
    echo
    echo "  -h|--help - Displays help text."
    echo
    echo "  --user-session - The username for which the certificates are being provided."
    echo
    echo "  --certificate certificate-file - The certificate file for the user."
    echo
    echo "  --private-key private-key-file - The private key file for the user."
    echo
    echo "  --key-manager-host km-host - Host for the Key Manager, e.g. nexus.symphony.com."
    echo
    echo "  --key-manager-port km-port - Port for the Key Manager, e.g. 8444."
    echo
    echo "  --session-manager-host sm-host - Host for the Session Manager, e.g. nexus.symphony.com."
    echo
    echo "  --session-manager-port sm-port - Port for the Session Manager, e.g. 8444."
    echo
    echo "  --agent-host agent-host - Host for the Agent, e.g. nexus.symphony.com."
    echo
    echo "  --agent-port agent-port - Port for the Agent, e.g. 443."
    echo
}

##
# Aborts the script execution and optionally displays an error message.
#
function abort {
    local message="$@"
    if [[ -z "$message" ]]
    then
        echo "[ERROR] An unknown error occurred"
    else
        echo "[ERROR] $message"
    fi
    exit 1
}

##
# Displays an info message in the console.
#
function info {
    local message="$@"
    if [[ -z "$message" ]]
    then
        echo "[INFO] Working..."
    else
        echo "[INFO] $message"
    fi
}

##
# Parses the input and adds information to shell variables.
#

function parseInput {
    info "Parsing input."

    while [[ $# -ge 1 ]]
    do
        local option="$1"

        case $option in
            #
            # handles --user-session
            --user-session)
                shift
                _param_user_session=$1
                shift
                ;;
            #
            # handles --user-certificate
            --certificate)
                shift
                _param_certificate=$1
                shift
                ;;
            #
            # handles --private-key
            --private-key)
                shift
                _param_private_key=$1
                shift
                ;;
            #
            # handles --session-manager-host
            --session-manager-host)
                shift
                _param_session_manager_host=$1
                shift
                ;;
            #
            # handles --session-manager-port
            --session-manager-port)
                shift
                _param_session_manager_port=$1
                shift
                ;;
            #
            # handles --key-manager-host
            --key-manager-host)
                shift
                _param_key_manager_host=$1
                shift
                ;;
            #
            # handles --key-manager-port
            --key-manager-port)
                shift
                _param_key_manager_port=$1
                shift
                ;;
            #
            # handles --agent-host
            --agent-host)
                shift
                _param_agent_host=$1
                shift
                ;;
            #
            # handles --agent-port
            --agent-port)
                shift
                _param_agent_port=$1
                shift
                ;;
            #
            # handles -h and --help options
            -h|--help)
                help
                exit 0
                ;;
            #
            # handles unknown options
            *)
                abort "Unkown option $option"
                ;;
        esac
    done

    if [[ -z "$_param_user_session" ]]
    then
        abort "Missing username information (use --user-session)."
    fi

    if [[ -z "$_param_certificate" || -z "$_param_private_key" ]]
    then
        abort "Missing certificate information (use --certificate and --private-key)."
    fi

    if [[ -z "$_param_session_manager_host" ||  -z "$_param_session_manager_port" ]]
    then
        abort "Missing session manager information (use --session-manager-host and --session-manager-port)."
    fi

    if [[ -z "$_param_key_manager_host" ||  -z "$_param_key_manager_port" ]]
    then
        abort "Missing key manager information (use --key-manager-host and --key-manager-port)."
    fi

    if [[ -z "$_param_agent_host" ||  -z "$_param_agent_port" ]]
    then
        abort "Missing agent information (use --agent-host and --agent-port)."
    fi

}

##
# checkConnectivity - checks if the agent, session manager and the key manager hosts are available and operating
# output - OK or NOK for each endpoint
#
function checkConnectivity {
    #
    # Session Manager check
    #
    echo
    echo "-----------------"
    info "hitting Session Manager for authentication"
    local session_token_result=$(wget -d --post-data "" --header="userSession: $_param_user_session" --certificate=$_param_certificate --private-key=$_param_private_key \
     -O - https://$_param_session_manager_host:$_param_session_manager_port/sessionauth/v1/authenticate)

    echo
    echo "-----------------"
    [[ $session_token_result =~ $SESSION_REGEX ]] && st_status="OK" || st_status="NOK"
    info "Session Token connectivity status: $st_status"

    #
    # Key Manager check
    #
    echo
    echo "-----------------"
    info "hitting Key Manager for authentication"
    local km_token_result=$(wget -d --post-data "" --header="userSession: $_param_user_session" --certificate=$_param_certificate --private-key=$_param_private_key \
     -O - https://$_param_key_manager_host:$_param_key_manager_port/keyauth/v1/authenticate)

    echo
    echo "-----------------"
    [[ $km_token_result =~ $KEY_REGEX ]] && km_status="OK" || km_status="NOK"
    info "Key Manager Token connectivity status: $km_status"

    #
    # Agent check
    #
    echo
    echo "-----------------"
    info "hitting Agent for connectivity"
    local agent_hc_result=$(wget -d -O - https://$_param_agent_host:$_param_agent_port/agent/v1/HealthCheck)

    echo
    echo "-----------------"
    [[ $agent_hc_result =~ $AGENT_REGEX ]] && agent_status="OK" || agent_status="NOK"
    info "Agent connectivity status: $agent_status"

    [[ $st_status == "OK" && $km_status == "OK" && $agent_status == "OK" ]] && connectivity_status="OK" || connectivity_status="NOK"

    echo
    echo "-----------------"
    if [[ $connectivity_status == "OK" ]] 
    then
       info "connectivity is OK."
    else
       abort "connectivity for the Integration Bridge is not OK." 
    fi
}


##
# Main function - coordinates script execution.
#
function main {
    parseInput "$@"
    checkConnectivity
}

##
# Run
#
main "$@"
