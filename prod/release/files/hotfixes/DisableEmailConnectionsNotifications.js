function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

function isUserConnectionEmailDisabled(podInfo) {
    var disableUserConnectionEmails = [ 1008, 5006, 5031, 5033, 105, 112 , 5011, 1011, 1009, 5015];
    // gs prod, gs uat, gs uat2, gs uat3, qa5, qa6, jpm-uat, jpm-prod, hsbc-prod, hsbc-uat
    return disableUserConnectionEmails;
}

function doStuffWithPodEntitlements(stuffToDo) {
    var podInfo = db.companyconfiguration.findOne({"configurationType":"podInfo"});
    var podEntitlements = db.companyconfiguration.findOne({"configurationType":"podEntitlements"});

    if (!podInfo || !podInfo.config) {
        error("no valid podInfo entry found in companyConfiguration, bailing out");
    } else if (!podEntitlements || !podEntitlements.config) {
        error("no valid podEntitlements entry found in companyConfiguration, bailing out");
    } else {
        var disableUserConnectionEmails = isUserConnectionEmailDisabled(podInfo);
        stuffToDo(disableUserConnectionEmails, podEntitlements);
    }

}

function setUserConnectionEmailDisabled() {
    doStuffWithPodEntitlements(function(disableUserConnectionEmails, podEntitlements) {
        db.companyconfiguration.update({"configurationType":"podEntitlements"},
            { $set: {"config.disableUserConnectionEmails": disableUserConnectionEmails} } );
    });
}

function validate() {
    doStuffWithPodEntitlements(function(disableUserConnectionEmails, podEntitlements) {
        if (disableUserConnectionEmails && disableUserConnectionEmails.length
                == podEntitlements.config.disableUserConnectionEmails.length) {
            success("disableUserConnectionEmails is set to " + disableUserConnectionEmails
            + " as it should be");
        } else {
            error("disableUserConnectionEmails is NOT set to " + disableUserConnectionEmails
            + " as it should be");
        }
    });
}

function backUp(){
    db.companyconfiguration.copyTo("companyconfiguaration_backup")
}
backUp()
setUserConnectionEmailDisabled();
validate();
