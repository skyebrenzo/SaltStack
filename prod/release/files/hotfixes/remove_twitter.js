/**
 * Created by aaron@symphony.com on 7/25/15.
 */

/*
 *  Note: this script is NOT intended to be run multiple times.
 *  
 *  Script description:
 *    1. Disable everyone's entitlement for Twitter
 *    2. Disable everyone's Twitter connector mapping
 *    3. Remove all filter rules for Twitter
 *    4. Deactivate the Twitter Connector user
 *    5. Remove the Twitter Connector
 */

db.users.find().forEach(function (user){
    // first, update the entitlement for Twitter to disabled
    
    if (user.entitlement != null){
        for (var i = 0; i < user.entitlement.length; i++){
            var currentEntitlement = user.entitlement[i];
            if (currentEntitlement.name === "twitterEnabled"){
                // disable Twitter entitlement for this user
                currentEntitlement.value = true;
                break;
            }
        }
    }

    // second, update the connector subdocument

    if (user.socialConnectors != null){
        // being cautious
        var index = user.socialConnectors.indexOf("tw");
        if (index > -1) {
            user.socialConnectors.splice(index, 1)
        }
    }

    // third, write the user back to the database
    db.users.update({"userId": user.userId},user);

});

// removes all filter rules that are for connectorid "tw"
db.filters.find().forEach(function (filter) {
     // traverse rules looking for Twitter filter rules 
    if (filter.ruleGroup == null || filter.ruleGroup.rules == null) { 
        return;
    }

    var rulesChanged = false;
    var rulesWithoutTwitter = new Array(); 
    // adding all rules that aren't Twitter to the array
    for (var i = 0; i < filter.ruleGroup.rules.length; i++) {
        var rule = filter.ruleGroup.rules[i];
        if (rule.connectorId != "tw") {
            rulesWithoutTwitter.push(rule);
        }else if (rule.connectorId == "tw") {
            rulesChanged = true;
        }
    }

    if (rulesChanged) {
        filter.ruleGroup.rules = rulesWithoutTwitter;
        db.filters.update({"_id": filter._id}, filter);
    }

});

 // deactivate the TwitterConnector user
 db.connectors.find({"connector_id": "tw"}).forEach(function (connector) { 
     var connectorUserId = connector.sys_account_id;
 
     db.users.find({"userId" : connectorUserId }).forEach(function (user) {
         // there should only be one user found
         user.active = false;
         user.deactivationDate = NumberLong(new Date().getTime());
         db.users.update({"userId" : user.userId}, user);
     });
 });
 
 // remove all "tw" connectors
 db.connectors.remove({"connector_id": "tw"});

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
