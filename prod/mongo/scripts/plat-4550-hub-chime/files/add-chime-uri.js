function udateSupportedUris() {
    var config = db.companyconfiguration.find( {"config.UriSchemesSupported": {$in: ["chime"]}});
    if (config.length() == 0) {
        db.companyconfiguration.update({"configurationType": "UriSchemesSupported"},
            {"$push": {"config.UriSchemesSupported": "chime"}}
        );
    } else {
        print("The URI scheme is already supported. skipping..... ");
    }
}

function error(message) {
  printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
  printjson({"response": true, "msg": message, "data": null});
}

function validate() {
    var config = db.companyconfiguration.find( {"config.UriSchemesSupported": {$in: ["chime"]}});
    if (config.length() == 1) {
        success("Successfully updated supported URI schemes config");
    } else {
        error("Failed to update supported URI schemes config");
    }

}

udateSupportedUris();
validate();
