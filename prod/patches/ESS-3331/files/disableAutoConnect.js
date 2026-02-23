function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}


function setAutoConnectDisabled() {
        db.companyconfiguration.update({"configurationType":"podEntitlements"},
            { $set: {"config.canAutoConnect": false } } );

}

function validate() {
    if (db.companyconfiguration.findOne({"configurationType": "podEntitlements"}).config.canAutoConnect == true){
        printjson({
            response: false,
            message: "Failed to configure entitlement: Disable Auto Connect.",
            data: "Caught exception: "
        });
    }else{
        printjson({
            response: true,
            message: "Successfully disabled pod entitlement: canAutoConnect",
            data: null
        });
    }
  
}

function backUp(){
    db.companyconfiguration.copyTo("companyconfiguaration_backup_hotfix_es_3331")
}
backUp()
setAutoConnectDisabled();
validate();
