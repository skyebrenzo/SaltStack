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
# Checks the result of the previous process and aborts if it was not successful (exit status 0).
#
function checkResult {
    local previousProcessResult=$?
    local message="$@"
    if [[ $previousProcessResult -ne 0 ]]
    then
        abort "$message"
    fi
}

function confirm {
    local message="$@"
    if [[ -z "$message" ]]
    then
        # missing confirmation message... aborts the script
        abort
    fi
    echo
    echo "$message"
    while true; do
        read -p "Confirm? (yes/no) " answer
        answer=$(echo $answer | tr '[:upper:]' '[:lower:]')
        case $answer in
            yes) return 0;;
            no) return 1;;
            * ) echo "Please answer yes or no.";;
        esac
    done
}

##
# Checks if the given element is in the provided array of elements.
#
function elementInArray () {
    local element=$1  
    local array="${@:2}"
    local arrayElement
    for arrayElement in $array
    do 
        [[ "$arrayElement" == "$element" ]] && return 0;
    done
    return 1
}

##
# Displays help text on how to use this script.
#
function help {
    echo
    echo "NOTE!!! This script should be used only on Salt Masters for Symphony cloud deployment."
    echo
    echo "This script provisions Integration Bridge bot certs on the Salt Master for one or all"
    echo "POD's controlled by the Salt Master. Certs will be provisioned only for the POD's that"
    echo "are configured with the Integration Bridge, and that is indicated by the presence of the"
    echo "provision_integration_bridge grain on one of the POD hosts."
    echo
    echo "If the POD already contains the cert for a given integration, it will not be recreated."
    echo
    echo "If the root cert is not present on the POD's certs directory, all certs will be recreated."
    echo
    echo "Usage: setup_certs.sh"
    echo "          [-h|--help]"
    echo "          --env <dev|qa|uat|prod|stage>"
    echo "          --pods <all|pod-names>"
    echo "          --pass password"
    echo
    echo "Arguments:"
    echo
    echo "  -h|--help - Displays help text."
    echo
    echo "  --env - Indicates the target environment (dev, qa, uat, prod, or stage)."
    echo
    echo "  --pods all - Perform certificate setup for all POD's configured to receive the Integration Bridge."
    echo
    echo "  --pods pod-names - Perform certificate setup only for the given POD's. Pod names separated by comma."
    echo
    echo "  --pass - The password for certificate creation (should match the POD's pillar information)."
    echo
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
            # handles --pod
            --env)
                shift
                _param_env=$1
                shift
                declare -a _const_validEnvironments=("dev" "qa" "uat" "prod" "stage")
                elementInArray "$_param_env" "${_const_validEnvironments[@]}"
                checkResult "Invalid --env value (use dev, qa, uat, prod, or stage)."
                ;;
            #
            # handles --pod
            --pods)
                shift
                _param_pods=$1
                shift
                IFS=', ' read -r -a _param_pods <<< "$_param_pods"
                ;;
            #
            # handles --pass
            --pass)
                shift
                _param_pass=$1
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

    if [[ -z "$_param_pods" ]]
    then
        abort "Missing POD information (use --pods)."
    fi

    if [[ -z "$_param_pass" ]]
    then
        abort "Missing password information (use --pass)."
    fi

    if [[ -z "$_param_env" ]]
    then
        abort "Missing environment information (use --env)."
    fi
}

##
# Gets the POD names (on the current master) on which the Integration Bridge should be deployed.
#
function getIbPodsForCurrentMaster {
    info "Retrieving POD information for this Salt Master."

    readonly _const_getPodNames="salt -C 'G@provision_integration_bridge:True or G@stype:integration-bridge_boot' grains.get pod_name"
    readonly _const_deleteLinesEndingWithCollon="sed '/:$/d'"
    readonly _const_deleteLinesEndingWithNoResponse="sed '/\[No response\]$/d'"
    readonly _const_removeSpacesFromBeginningOfLine="sed -e 's/^[ \t]*//'"
    readonly _const_sortPodNames="sort"
    readonly _const_appendLinesSeparatedbySpace="tr '\n' ' '"

    readonly _const_getIbridgePodNames="$_const_getPodNames | 
                                        $_const_deleteLinesEndingWithCollon | 
                                        $_const_deleteLinesEndingWithNoResponse |
                                        $_const_removeSpacesFromBeginningOfLine |
                                        $_const_sortPodNames |
                                        $_const_appendLinesSeparatedbySpace"

    _global_ibridgePods=($(eval $_const_getIbridgePodNames))
    checkResult "Unable to retrieve POD information for this Salt Master."
}

##
# Gets the target POD's according to the user input. If a POD is not available, will display an
# error and abort the process.
#
function getTargetPods {
    info "Checking consistency of --pods parameter."
    if [[ "$_param_pods" == "all" ]]
    then
        _global_targetedPods=("${_global_ibridgePods[@]}")
    else
        local pod
        for pod in "${_param_pods[@]}"
        do
            elementInArray "$pod" "${_global_ibridgePods[@]}"
            checkResult "POD $pod has not been identified as an Integration Bridge POD on this Salt Master. Integration Bridge POD's: ${_global_ibridgePods[@]}."
        done
        _global_targetedPods=("${_param_pods[@]}")
    fi
    confirm "Target POD's are: ${_global_targetedPods[@]}."
    checkResult "Aborting... Target POD's have not been confirmed by the user."
}

##
# Returns the list of applications that do not have certs created in the given directory.
#
function setupRootKeyAndCert {
    local podCertsDir=$1
    info "Checking root key and cert."

    if [[ -f "$podCertsDir/root-key.pem" && -f "$podCertsDir/root-cert.pem" ]]
    then
        info "Root key and cert already exist."
        _global_newRootCert=false
    else
        info "Creating root key and cert at $podCertsDir."
        _global_newRootCert=true
        openssl req -x509 -newkey rsa:4096 -passout pass:$_param_pass \
          -subj "/CN=ib-provisioning/O=Symphony Communications LLC/C=US" \
          -keyout $podCertsDir/root-key.pem -out $podCertsDir/root-cert.pem -days 3650
        checkResult "Failed to create root key and cert at $podCertsDir."
        info "Root key and cert created at $podCertsDir."
    fi
}

##
# Returns the list of applications that do not have certs created in the given directory.
#
function getListOfAppsWithoutCerts {
    local podCertsDir=$1

    if [[ "$_global_newRootCert" = true ]]
    then
        info "New root cert has been created. Certs will be created for all apps."
        _global_appsWithoutCerts=("${_const_apps[@]}")
    else
        _global_appsWithoutCerts=()
        info "Checking missing app certs."

        local app
        for app in "${_const_apps[@]}"
        do
            if [[ ! -f "$podCertsDir/$app.pem" || ! -f "$podCertsDir/$app.p12" ]]
            then
                _global_appsWithoutCerts=("${_global_appsWithoutCerts[@]}" "$app")
            fi
        done

        if [[ ${#_global_appsWithoutCerts[@]} -eq 0 ]]
        then
            info "Certs already exist for all apps: ${_const_apps[@]}."
        else
            info "Certs missing for the following apps: ${_global_appsWithoutCerts[@]}."
        fi
    fi
}

##
# Returns the list of applications that do not have certs created in the given directory.
#
function createCertsForApps {
    local podCertsDir=$1

    if [[ ${#_global_appsWithoutCerts[@]} -eq 0 ]]
    then
        info "No missing certs at $podCertsDir."
        return
    fi

    local caCert="$podCertsDir/root-cert.pem"
    local caKey="$podCertsDir/root-key.pem"

    info "Generating certificates for the following apps: ${_global_appsWithoutCerts[@]}."

    local app
    for app in "${_global_appsWithoutCerts[@]}"
    do
        info "Generating certs for $app."

        local username=${_const_usernames[$app]}

        openssl genrsa -aes256 -passout pass:$_param_pass \
          -out $podCertsDir/$app-key.pem 2048
        checkResult "Failed to create key for $app."

        openssl req -new -key $podCertsDir/$app-key.pem \
          -passin pass:$_param_pass \
          -subj "/CN=$username/O=Symphony Communications LLC/OU=NOT FOR PRODUCTION USE/C=US" \
          -out $podCertsDir/$app-req.pem
        checkResult "Failed to create cert request for $app."

        openssl x509 -req -sha256 -days 2922 -in $podCertsDir/$app-req.pem \
          -CA $caCert -CAkey $caKey -passin pass:$_param_pass \
          -out $podCertsDir/$app.pem -set_serial 0x1
        checkResult "Failed to create cert for $app."

        openssl pkcs12 -export -out $podCertsDir/${app}.p12 \
          -aes256 -in $podCertsDir/$app.pem -inkey $podCertsDir/$app-key.pem \
          -passin pass:$_param_pass -passout pass:$_param_pass
        checkResult "Failed to create p12 file for $app."

        info "Completed: $app Username: $username."
    done

    info "Certs generated at $podCertsDir for the following apps: ${_global_appsWithoutCerts[@]}."
}

##
# Returns the list of applications that do not have public and private keys created in the given directory.
#
function getListOfAppsWithoutKeys {
    local podCertsDir=$1

    _global_appsWithoutKeys=()
    info "Checking missing app public and private keys."

    local app
    for app in "${_const_apps_key[@]}"
    do
        if [[ ! -f "$podCertsDir/${app}_app.pkcs8" || ! -f "$podCertsDir/${app}_app_pub.pem" || ! -f "$podCertsDir/${app}_app.p12" ]]
        then
            _global_appsWithoutKeys=("${_global_appsWithoutKeys[@]}" "$app")
        fi
    done

    if [[ ${#_global_appsWithoutKeys[@]} -eq 0 ]]
    then
        info "Application key pair already exist for all apps: ${_const_apps[@]}."
    else
        info "Application key pair missing for the following apps: ${_global_appsWithoutKeys[@]}."
    fi
}

##
# Generate application key pair
#
function createKeyPairForApps {
    local podCertsDir=$1

    if [[ ${#_global_appsWithoutKeys[@]} -eq 0 ]]
    then
        info "No missing certs at $podCertsDir."
        return
    fi

    info "Generating key pairs for the following apps: ${_global_appsWithoutKeys[@]}."

    local caCert="$podCertsDir/root-cert.pem"
    local caKey="$podCertsDir/root-key.pem"

    local app
    for app in "${_global_appsWithoutKeys[@]}"
    do
        info "Generating application key pair for $app."

        local username=${_const_usernames[$app]}

        openssl genrsa -out $podCertsDir/${app}_app_key.pem 1024
        checkResult "Failed to create private key for $app."

        openssl req -new -key $podCertsDir/${app}_app_key.pem \
          -subj "/CN=$username/O=Symphony Communications LLC/OU=NOT FOR PRODUCTION USE/C=US" \
          -out $podCertsDir/${app}_app_req.pem -days 3650
        checkResult "Failed to create cert request for $app."

        openssl x509 -req -sha256 -days 3650 -in $podCertsDir/${app}_app_req.pem \
          -CA $caCert -CAkey $caKey -passin pass:$_param_pass \
          -out $podCertsDir/${app}_app.pem -set_serial 0x1
        checkResult "Failed to create cert for $app."

        openssl pkcs8 -topk8 -nocrypt -in $podCertsDir/${app}_app_key.pem \
          -out $podCertsDir/${app}_app.pkcs8
        checkResult "Failed to create PKCS8 file for $app."

        openssl x509 -pubkey -noout -in $podCertsDir/${app}_app.pem > $podCertsDir/${app}_app_pub.pem
        checkResult "Failed to create public key for $app."

        openssl pkcs12 -export -out $podCertsDir/${app}_app.p12 \
          -in $podCertsDir/${app}_app.pem -inkey $podCertsDir/${app}_app_key.pem \
          -passout pass:$_param_pass
        checkResult "Failed to create p12 file for $app."

        info "Completed key pair generation: $app"
    done

    info "Key pairs generated at $podCertsDir for the following apps: ${_global_appsWithoutKeys[@]}."
}

##
# Triggers the certificate setup process for each of the target POD's.
#
function setupCertificatesForPod {
    local pod=$1
    local podCertsDir="/data/salt/_a_binaries/integration_bridge/$_param_env/$pod/certs"
    info "Setting up certs for $pod."

    if [[ ! -d $podCertsDir ]]
    then
        info "Creating $podCertsDir."
        \mkdir -p $podCertsDir
        checkResult "Failed to create directory $podCertsDir."
    fi

    info "Setting up certs at $podCertsDir."
    setupRootKeyAndCert "$podCertsDir"
    getListOfAppsWithoutCerts "$podCertsDir"
    createCertsForApps "$podCertsDir"
    getListOfAppsWithoutKeys "$podCertsDir"
    createKeyPairForApps "$podCertsDir"
}

##
# Triggers the certificate setup process for each of the target POD's.
#
function setupCertificatesForTargetPods {
    info "Setting up certificates for the target POD's: ${_global_targetedPods[@]}."
    local pod
    for pod in "${_global_targetedPods[@]}"
    do
        setupCertificatesForPod $pod
    done
    info "Certificates setup complete."
}

##
# Coordinates the certificate setup process.
#
function runSetupProcess {
    getIbPodsForCurrentMaster
    getTargetPods
    setupCertificatesForTargetPods
}

##
# Main function - coordinates script execution.
#
function main {
    parseInput "$@"
    runSetupProcess
}

##
# Constants definitions.
#

declare -a _const_apps=("jira" "salesforce" "universal" "zapier" "github" "trello")
declare -a _const_apps_key=("jira")

# The usernames array maps the username for each application. Although it
# matches the application name in most cases, they are distinct pieces of
# information and the universal webhook user has a name that does not match
# the application name.
declare -A _const_usernames 
_const_usernames[jira]=jiraWebHookIntegration 
_const_usernames[github]=githubWebHookIntegration 
_const_usernames[salesforce]=salesforceWebHookIntegration 
_const_usernames[zapier]=zapierWebHookIntegration 
_const_usernames[trello]=trelloWebHookIntegration 
_const_usernames[universal]=simpleWebHookIntegration 

##
# Run
#
main "$@"
