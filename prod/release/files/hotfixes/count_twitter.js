function validate() {
  var user_entitlement = db.users.find({entitlement:{"name" : "twitterEnabled","value" : true}}).count();
  var user_socialConnectors = db.users.find({socialConnectors:"tw"}).count();
  var filters = db.filters.find({"ruleGroup.rules.connectorId":"tw"}).count();
  var tw_connector = db.connectors.find({connector_id:"tw"}).count();
  var tw_user = db.users.find({username:"twittercontentprovider", active:false}).count();
  var baseUrl;  
  db.companyconfiguration.find({"configurationType" : "podInfo"}, {"config.baseUrl":true}).forEach( function(info) {
    baseUrl  = info.config.baseUrl;
  })  

  if (user_entitlement != 0 || user_socialConnectors != 0  || filters != 0 || tw_connector != 0 || tw_user != 1) {
      msg = baseUrl + ". Error removing Twitter." + " User Entitlements: " + user_entitlement + ". User Social Connectors: " + user_socialConnectors;
      msg +=  ". Filters: " + filters + ". Twitter Connector: " + tw_connector + ". Disabled Twitter user: " + tw_user;
      printjson({result:false, msg: msg});
  } else {
      msg = baseUrl + ". Succedeed removing Twitter";
      printjson({result:true, msg: msg});
  }
  
}

validate();
