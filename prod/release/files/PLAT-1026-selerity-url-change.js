function updateUrl() {
    var selerity = db.appsrepository.findOne({appGroupId: "selerity"});
    if (selerity && 
        selerity.assets.loadUrl != "https://context-private.selerityinc.com/selerity?apikey=L0xs5-Tn_oevZOMtbOm9hy9EuzyX56zejjtw72jzkFY") {
        db.appsrepository.update({appGroupId: "selerity"}, {
            $set: {"assets.loadUrl": "https://context-private.selerityinc.com/selerity?apikey=L0xs5-Tn_oevZOMtbOm9hy9EuzyX56zejjtw72jzkFY"}
        });
        db.appsrepository.update({appGroupId: "selerity"}, {
            $set: {"domain": ".selerityinc.com"}
        });
    }
}


function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

function validate() {
    var validated = true;
    var selerity = db.appsrepository.findOne({appGroupId: "selerity"});
    if (selerity.assets.loadUrl != "https://context-private.selerityinc.com/selerity?apikey=L0xs5-Tn_oevZOMtbOm9hy9EuzyX56zejjtw72jzkFY") {
        validated = false;
    }
    if (validated) {
        success("selerity url update completed");
    } else {
        error("selerity url update failed");
    }
}

var podConfig = db.getCollection('companyconfiguration').findOne({"config.baseUrl": {$exists: true}});
if ((podConfig.config.baseUrl != "https://my.symphony.com") &&
    (podConfig.config.baseUrl != "https://qa8.symphony.com") &&
    (podConfig.config.baseUrl != "https://qa7.symphony.com")) {
    updateUrl();
    validate();
} else {
    success("Selerity URL update did not run b/c it is not a public pod");
}
