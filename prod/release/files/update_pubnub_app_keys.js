var mappings = {
    "com.symphony.android.messaging.mi":        ["REPLACE_ME_PUBNUB_ANDROID_MOBILEIRON_PUBLISH_KEY", "REPLACE_ME_PUBNUB_ANDROID_MOBILEIRON_SUBSCRIBE_KEY"],
    "com.symphony.android.messaging.intune":    ["REPLACE_ME_PUBNUB_ANDROID_INTUNE_PUBLISH_KEY", "REPLACE_ME_PUBNUB_ANDROID_INTUNE_SUBSCRIBE_KEY"],
    "com.symphony.android.messaging.good":      ["REPLACE_ME_PUBNUB_ANDROID_GOOD_PUBLISH_KEY", "REPLACE_ME_PUBNUB_ANDROID_GOOD_SUBSCRIBE_KEY"],
    "com.symphony.android":                     ["REPLACE_ME_PUBNUB_ANDROID_PLAY_PUBLISH_KEY", "REPLACE_ME_PUBNUB_ANDROID_PLAY_SUBSCRIBE_KEY"],
    "com.symphony.mobileiron":                  ["REPLACE_ME_PUBNUB_IOS_MOBILEIRON_PUBLISH_KEY", "REPLACE_ME_PUBNUB_IOS_MOBILEIRON_SUBSCRIBE_KEY"],
    "com.symphony.intune":                      ["REPLACE_ME_PUBNUB_IOS_INTUNE_PUBLISH_KEY", "REPLACE_ME_PUBNUB_IOS_INTUNE_SUBSCRIBE_KEY"],
    "com.symphony.good":                        ["REPLACE_ME_PUBNUB_IOS_GOOD_PUBLISH_KEY", "REPLACE_ME_PUBNUB_IOS_GOOD_SUBSCRIBE_KEY"],
    "com.symphony.communicate":                 ["REPLACE_ME_PUBNUB_IOS_COMMUNICATE_PUBLISH_KEY", "REPLACE_ME_PUBNUB_IOS_COMMUNICATE_SUBSCRIBE_KEY"]
};

function createPubnubKeysTable() {
    db.createCollection("pubnubkeys");
    db.getCollection("pubnubkeys").createIndex({"applicationId": 1}, {"unique": true});
}

function update() {
    for (var key in mappings) {
        db.getCollection("pubnubkeys").update(
            {applicationId: key},
            {applicationId: key, publishKey: mappings[key][0], subscribeKey: mappings[key][1]},
            {upsert: true}
        );
    }
}

function validate() {
    var isValid = db.getCollection("pubnubkeys").count({applicationId: {$exists: true}}) >= 8;
    var keys = [];
    for (var key in mappings) {
        keys.push(key);
    }

    db.getCollection("pubnubkeys").find({applicationId: {$in: keys}}).forEach(function (entry) {
        var v = mappings[entry.applicationId];
        if (mappings[entry.applicationId][0] != entry.publishKey ||
            mappings[entry.applicationId][1] != entry.subscribeKey ||
            entry.publishKey.startsWith("<REPLACE_ME") ||
            entry.subscribeKey.startsWith("<REPLACE_ME")) {
            isValid = false;
        }
    });
    return isValid;
}

try {
    if (!db.getCollection("pubnubkeys").exists()) {
        createPubnubKeysTable();
    }

    update();
    if (validate()) {
        printjson({response: true, message: "Created applicationId/pubnub key pair records for mobile", data: null});
    } else {
        printjson({response: false, message: "Failed to create applicationId/pubnub key pair records for mobile", data: null});
    }
} catch (e) {
    printjson({response: false, message: "Failed to created applicationId/pubnub key pair records for mobile", data: "Caught exception: " + e});
}
