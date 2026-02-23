//This is a script to manually enable/disable a user's client diagnostics.

var enable = false;

function updateDiagnosticSetting(value){
    db.companyconfiguration.update({"configurationType" : "default_settings"}, {$set: {"config.data.ACCOUNT.diagnosticsEnabled": value}});
    db.settings.update({}, {$set: {"ACCOUNT.diagnosticsEnabled": value}}, {multi: true, upsert: true});
}

function validate(value){
    if (db.settings.findOne({"ACCOUNT.diagnosticsEnabled": !value})){
        printjson({
            response: false,
            msg: "'Updating client diagnostics failed",
            data: null
        });
    }else if (db.companyconfiguration.findOne({"config.data.ACCOUNT.diagnosticsEnabled": !value})){
        printjson({
            response: false,
            msg: "'Updating client diagnostics failed",
            data: null
        });
    }
    else{
        printjson({
            response: true,
            msg: "'Successfully updated Client diagnostics to: " + value,
            data: null
        });
    }
}


updateDiagnosticSetting(enable);
validate(enable);

