

function disablePodLevelElectronSearchFeature(){
    db.﻿companyconfiguration.update({configurationType:"podInfo"},{$set:{"config.featureElectronSearch":false}}, {upsert:true})
}

function validatePodLevelElectronSearchFeatureIsDisabled(){

    var podInfo = db.﻿companyconfiguration.findOne({configurationType:"podInfo"});
    var enabled = podInfo.config.featureElectronSearch;
    if (!enabled) {
        printjson({
            "response": true,
            "msg": "SUCCESS: electron Search is disabled in the pod",
            "data": null
        });
    } else {
        printjson({
            "response": false,
            "msg": "FAILURE: ElectronSearch is still enabled in the pod" ,
            "data": null
        });
    }
}


disablePodLevelElectronSearchFeature();
validatePodLevelElectronSearchFeatureIsDisabled();
