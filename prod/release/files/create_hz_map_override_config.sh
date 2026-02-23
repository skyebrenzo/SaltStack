#!/bin/bash

executable="/opt/zookeeper/bin/zkCli.sh"
root_path="/Symphony/ServiceConfiguration"

$executable create "$root_path/override.symphonySession" ""
$executable create "$root_path/override.symphonySession/max-size-policy" "PER_NODE"
$executable create "$root_path/override.symphonySession/max-size" "1000000"
$executable create "$root_path/override.symphonySession/max-idle-seconds" "600"
$executable create "$root_path/override.symphonySession/eviction-policy" "LRU"

$executable create "$root_path/override.maestrouser" ""
$executable create "$root_path/override.maestrouser/max-size-policy" "PER_NODE"
$executable create "$root_path/override.maestrouser/max-size" "30000"
$executable create "$root_path/override.maestrouser/max-idle-seconds" "3600"
$executable create "$root_path/override.maestrouser/eviction-policy" "LFU"
$executable create "$root_path/override.maestrouser/eviction-percentage" "15"
$executable create "$root_path/override.maestrouser/time-to-live-seconds" "86400"

$executable create "$root_path/override.extensionAppTokens" ""
$executable create "$root_path/override.extensionAppTokens/max-size-policy" "PER_PARTITION"
$executable create "$root_path/override.extensionAppTokens/max-size" "10000"
$executable create "$root_path/override.extensionAppTokens/max-idle-seconds" "300"
$executable create "$root_path/override.extensionAppTokens/time-to-live-seconds" "300"

$executable create "$root_path/override.configurationAuthenticationTokens" ""
$executable create "$root_path/override.configurationAuthenticationTokens/max-size-policy" "PER_PARTITION"
$executable create "$root_path/override.configurationAuthenticationTokens/max-size" "10000"
$executable create "$root_path/override.configurationAuthenticationTokens/max-idle-seconds" "300"
$executable create "$root_path/override.configurationAuthenticationTokens/time-to-live-seconds" "300"

$executable create "$root_path/override.temporaryAuthorization" ""
$executable create "$root_path/override.temporaryAuthorization/max-size-policy" "PER_NODE"
$executable create "$root_path/override.temporaryAuthorization/max-size" "1000"
$executable create "$root_path/override.temporaryAuthorization/max-idle-seconds" "600"
$executable create "$root_path/override.temporaryAuthorization/eviction-policy" "LRU"
