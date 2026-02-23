
n rollback() {
    var spcapiq = db.appsrepository.findOne({appGroupId: "spcapiq"});
    if (spcapiq) {
        db.appsrepository.update({appGroupId: "spcapiq"}, {
            $set: {"assets.loadUrl": "https://symphony.spcapitaliq.com/symphony/content/symphony-spcapiq-app.html"}
        });
         db.appsrepository.update({appGroupId: "spcapiq"}, {
            $set: {"domain": ".spcapitaliq.com"}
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
    var spcapiq = db.appsrepository.findOne({appGroupId: "spcapiq"});
    if (spcapiq.assets.loadUrl != "https://symphony.spcapitaliq.com/symphony/content/symphony-spcapiq-app.html") {
        validated = false;
    }
    if (validated) {
        success("spcapiq url rollback completed");
    } else {
        error("spcapiq url rollback failed");
    }
}


rollback();
validate();
