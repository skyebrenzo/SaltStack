/**
 * HOTFIX FOR ES-1303 and SUP-172
 */

if (db.companyconfiguration.findOne({"configurationType": "podEntitlements"}) == null) {

    var warnedWhenCommunicatingExternally = false;

    var existingOldConfigType = db.companyconfiguration.findOne({"configurationType": "warnedWhenCommunicatingExternally"});
    if (existingOldConfigType != null) {
        warnedWhenCommunicatingExternally = existingOldConfigType.config.warnedWhenCommunicatingExternally;
        db.companyconfiguration.remove(
            {"configurationType": "warnedWhenCommunicatingExternally"},
            {multi: true}
        );
    }

    var podEntitlementsConfig = {
        "configurationType": "podEntitlements",
        "config": {
            "warnedWhenCommunicatingExternally": warnedWhenCommunicatingExternally
        }
    };

    db.companyconfiguration.insert(podEntitlementsConfig);
}

function validate() {
    if (db.companyconfiguration.findOne({"configurationType": "podEntitlements"}) == null) {
        printjson({response: false, msg: "FAILURE - Table not created properly, please re-run the script."});
    } else {
        printjson({response: true, msg: "Success!"});
    }
}

validate();
