

function disableUserElectronSearchFeature(){
    db.settings.update({"DESKTOP.enableElectronSearch":true},{$set:{"DESKTOP.enableElectronSearch":false}}, {multi:true})
}

function validateUserElectronSearchFeatureIsDisabled(){
    var enabledCount = 0;
    enabledCount = db.settings.find({"DESKTOP.enableElectronSearch":true}).count();
    if (enabledCount == 0) {
        printjson({
            "response": true,
            "msg": "SUCCESS: all previously enabled electronSearch switches are disabled now.",
            "data": null
        });
    } else {
        printjson({
            "response": false,
            "msg": "FAILURE: There are still enabled user electronSearch switches. count = " + enabledCount,
            "data": null
        });
    }
}


disableUserElectronSearchFeature();
validateUserElectronSearchFeatureIsDisabled();
