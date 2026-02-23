function rollback() {
    var selerity = db.appsrepository.findOne({appGroupId: "selerity"});
    if (selerity) {
        db.appsrepository.update({appGroupId: "selerity"}, {
            $set: {"assets.loadUrl": "https://context.seleritycorp.com/selerity"}
        });
         db.appsrepository.update({appGroupId: "selerity"}, {
            $set: {"domain": ".seleritycorp.com"}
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
    if (selerity.assets.loadUrl != "https://context.seleritycorp.com/selerity") {
        validated = false;
    }
    if (validated) {
        success("selerity url rollback completed");
    } else {
        error("selerity url rollback failed");
    }
}

var podConfig = db.getCollection('companyconfiguration').findOne({"config.baseUrl": {$exists: true}});
if ((podConfig.config.baseUrl != "https://my.symphony.com") &&
    (podConfig.config.baseUrl != "https://qa8.symphony.com") && 
    (podConfig.config.baseUrl != "https://qa7.symphony.com") ) {
    rollback();
    validate();
} else {
    success("Selerity URL rollback did not run b/c it is not a public pod");
}
