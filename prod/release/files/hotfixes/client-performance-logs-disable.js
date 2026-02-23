/**
 * This setting disable performance logs to be sent from SFE desktop client to the backend.
 * @param value
 */
var enable = false;

function update(value){
    var logPerformance = {
        "name": "logPerformance",
        "alias": "LOG_PERFORMANCE",
        "description": "Enable performance log for SFE",
        "type": "BOOLEAN",
        "defaultValue": true,
        "value": value
    };
    db.podsettings.update({"name": "logPerformance"}, logPerformance, {upsert: true});
}

function validate(value){
    var logP = db.podsettings.findOne({"name": "logPerformance"})
    if (logP == null || logP.value != value) {
        error("Failed to add logPerformance to podSetting");
    }else{
        success("Successfully added logPerformance to podSetting");
    }
}

function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

update(enable)
validate(enable);