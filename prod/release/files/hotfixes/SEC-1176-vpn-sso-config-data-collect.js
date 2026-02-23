var SSOConfig = db.companyconfiguration.findOne({"configurationType":"SSO"});
var podInfo = db.companyconfiguration.findOne({"configurationType":"podInfo"});
if(SSOConfig){
  printjson({'KeyManagerUrl': podInfo.config['keyManagerUrl'], 'baseUrl':podInfo.config['baseUrl'],'SymphonyEntityId' : SSOConfig.config['symphony-entityid'], 'SymphonyACS-Url' : SSOConfig.config['symphony-acsurl'], "idp-entityid":SSOConfig.config["idp-entityid"], "idp-ssoendpoint":SSOConfig.config["idp-ssoendpoint"], "sso-enabled":SSOConfig.config["sso-enabled"] });
} else {
    printjson({'KeyManagerUrl': podInfo.config['keyManagerUrl'], 'baseUrl':podInfo.config['baseUrl'],'SSO' : 'not configured' });
}
