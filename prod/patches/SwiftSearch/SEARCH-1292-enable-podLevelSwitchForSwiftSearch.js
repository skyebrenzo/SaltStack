

function enablePodLevelElectronSearchFeature(){
    db.﻿companyconfiguration.update({configurationType:"podInfo"},{$set:{"config.featureElectronSearch":true}}, {upsert:true})
}

function validatePodLevelElectronSearchFeatureIsEnabled(){

    var podInfo = db.﻿companyconfiguration.findOne({configurationType:"podInfo"});
    var enabled = podInfo.config.featureElectronSearch;
    if (enabled) {
        printjson({
            "response": true,
            "msg": "SUCCESS: electron Search is enabled in the pod",
            "data": null
        });
    } else {
        printjson({
            "response": false,
            "msg": "FAILURE: ElectronSearch is still disabled in the pod" ,
            "data": null
        });
    }
}


enablePodLevelElectronSearchFeature();
validatePodLevelElectronSearchFeatureIsEnabled();
