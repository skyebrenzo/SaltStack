## ================================================================================================================================
## The infra.security.assets.saltmaster states install certificates and related artifacts from source directories, on the salt master,
## to target directories, also on the salt masters; the target directories are then used by application salt states (e.g. tomcat,
## nginx, hbase, etc) to source security artifacts.
##
## The source directories contains versioned, immutable security artifacts.
##
## The 'security_assets_source_dir' - variable points to a directory that contains fixed, immutable, versioned security artifacts
## The 'security_assets_target_dir' - variable points to a directory used by salt application states to pull in security artifacts
##
## The 'security_apps_dir'          - variable points to a directory used by salt application states to pull in security artifacts
##
## root is /data/salt/_a_binaries/certs/
##
## Example Settings:
##
## 1 security_assets_source_dir = [assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3 | assets/sym/godaddy/wildcard/chat/current]
## 2 security_assets_target_dir = [symphony.com | symphony.com2 | symphony.com3 | symphony_current]
## 3 security_apps_dir          = [symphony.com | symphony.com2 | symphony.com3 | symphony_current]
##
## Generally, security_assets_target_dir is equal to security_apps_dir but they can be different.
##
## Scenario1: install new security items to apps directory symphony.com3 while not interferring with regular application salt state execution that use symphony.com2
##
## security_assets_source_dir   = assets/sym/godaddy/wildcard/chat/symphony.com2_20170911_v3
## security_assets_target_dir   = symphony.com3        <<---  update this directory with new artifacts
## security_apps_dir            = symphony.com2        <<<--- used by application salt states...
##
## once the update into symphony.com3 is complete, then change security_apps_dir to point to symphony.com3
## ================================================================================================================================