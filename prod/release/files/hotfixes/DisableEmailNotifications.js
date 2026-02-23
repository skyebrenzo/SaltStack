var accountSettings = {
    "type": "ACCOUNT",
    "sortConversationsByUnread": true,
    "enableEmailNotifications": false,
    "notifyMentionsViaEmail": false,
    "notifyIMsViaEmail": false,
    "diagnosticsEnabled": false
}


function update() {
    db.companyconfiguration.update({"configurationType": "default_settings"}, {$set: {"config.data.ACCOUNT": accountSettings}})

    db.settings.update({ $or: [{"ACCOUNT.notifyIMsViaEmail": true}, {"ACCOUNT.notifyMentionsViaEmail" : true}]}, { $set: {
        "ACCOUNT.enableEmailNotifications": false,
        "ACCOUNT.notifyMentionsViaEmail": false,
        "ACCOUNT.notifyIMsViaEmail": false,
    }}, { upsert:false, multi: true})
}

function validate() {
    var config = db.companyconfiguration.findOne({"configurationType": "default_settings"}).config;
    if (config.data.ACCOUNT.enableEmailNotifications) {
        error("failed to disable email notifications");
        return;
    }
    if (db.settings.findOne({ $or: [{"ACCOUNT.notifyIMsViaEmail": true}, {"ACCOUNT.notifyMentionsViaEmail" : true}]})){
        error("failed to disable email notifications");
        return;
    }
    success("email notifications successfully disabled.");
}

function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

update();
validate();
