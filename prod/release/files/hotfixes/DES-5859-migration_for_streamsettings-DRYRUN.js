/**
 * Jira: https://perzoinc.atlassian.net/browse/DES-5859
 * Settings table schema: https://github.com/SymphonyOSF/SBE/blob/dev/settings-web/src/main/resources/swagger.yml
 * DES-5859 initial stream settings migration
 * DES-7435 fixing migration issue where we were not setting field notificationType
 * ES-3646 fixing migration issue for GS Dataset
 */

var streamsettings = "streamsettings";
var debug = false;

function ensureStreamSettingsCollection() {
    if (db.getCollection(streamsettings).exists() == null) {
        db.createCollection(streamsettings);
        db.getCollection(streamsettings).ensureIndex({"streamId": 1, "userId": 1}, { unique: true });
        if (db.getCollection(streamsettings).exists() == null) {
            throw "Failed to create collection " + streamsettings
        }
    }
}

function imMigration(userId, entry) {
    var defaultToastColor = "#b5616a";
    if (entry != null) {
        db.getCollection('instantchats').find({userIds: {$in: [userId]}}).forEach(function(imChat) {
            try {
                if (db.getCollection(streamsettings).findOne({
                        streamId: imChat.threadId.base64(),
                        userId: userId,
                        type: "IM"
                    }) == null) {
                }
            } catch (e) {
                if (debug) {
                    print("IM migration error: userId = " + userId + ", exception: " + e);
                    printjson(imChat);
                }
            }
        });
    }
}

function roomMigration(userId, roomSetting) {
    var defaultToastColor = "#b5616a";
    if (roomSetting != null) {
        db.getCollection('userrooms').find({userId: userId}).forEach(function(roomChat) {
            try {
                if (roomChat.threadId != null && db.getCollection(streamsettings).findOne({
                        streamId: roomChat.threadId.base64(),
                        userId: userId,
                        type: "CHATROOM"
                    }) == null) {
                }
            } catch (e) {
                if (debug) {
                    print("userrooms migration error: userId = " + userId + ", exception: " + e);
                    printjson(roomChat)
                }
            }
        });
    }
}

function signalMigration(userId, signalSetting) {
    var defaultToastColor = "#b5616a";
    if (signalSetting != null) {
        db.getCollection('filters').find({filterType: "CHANNEL", userId: userId}).forEach(function(signal) {
            try {
                if (db.getCollection(streamsettings).findOne({
                        streamId: signal._id,
                        userId: userId,
                        type: "SIGNAL"}) == null ) {
                }
            } catch (e) {
                if (debug) {
                    print("filters migration error: userId = " + userId + ", exception: " + e);
                    printjson(signal);
                }
            }
        });
    }
}


function appWideViewConfigsMigration(entry) {
    if (entry.config != null && entry.config.appWideViewConfigs != null && entry.config.appWideViewConfigs.DESKTOP != null) {
        var config = entry.config.appWideViewConfigs.DESKTOP;
        if (config.IM != null) {
            imMigration(entry._id, config.IM);
        }

        if (config.CHATROOM != null) {
            roomMigration(entry._id, config.CHATROOM);
        }

        if (config.CHANNEL != null) {
            signalMigration(entry._id, config.CHANNEL);
        }
    }
}

function getUserViewSpecificConfig(config, searchKey, type) {
    var result = {
        streamId: searchKey.streamId,
        userId: searchKey.userId,
        type: type
    };
    result.showToast = config.showNotification == true;
    result.blinkToast = config.blink == true;
    result.persistToast = config.persist == true;
    result.toastColor = config.notificationColor == null ? "#b5616a" : config.notificationColor;
    result.playSound = config.playSound == true;
    result.notificationType = config.showStreamAlerts == true ? "BLINKING" : "NUMBERED";
    return result;
}

function streamConfigMigration(entry) {
    var searchKey = {};
    var processed = false;
    try {
        var threadId = new BinData(0, entry.viewId);
        if (db.getCollection("instantchats").findOne({threadId: threadId}) != null) {
            searchKey = {streamId: entry.viewId, userId: entry.userId, type: "IM"};
        } else if (db.getCollection("userrooms").findOne({threadId: threadId}) != null) {
            searchKey = {streamId: entry.viewId, userId: entry.userId, type: "CHATROOM"};
        }
        processed = true;
    } catch (ignore) {}

    if (!processed) {
        var isSignal = false;
        try {
            isSignal = db.getCollection("filters").findOne({_id: new ObjectId(entry.viewId),
                    userId: entry.userId, filterType: "CHANNEL"}) != null;
        } catch (ignore) {}

        if (isSignal) {
            searchKey = {streamId: entry.viewId, userId: entry.userId, type: "SIGNAL"};
        }
    }
}

function migrateStreamSettings() {
    var userappTotal = db.getCollection("userappconfig").count();
    var userviewTotal = db.getCollection('userviewconfigs').find({config: {$exists: true, $ne: {}}}).count();

    var imTotal = db.getCollection('instantchats').count();
    var userroomTotal = db.getCollection('userrooms').count();
    var filterTotal = db.getCollection('filters').count();
    if (userappTotal + userviewTotal > 30 * 1000) {
        print("\n--------- !!!!!! THIS MIGRATION TAKES A LONG TIME TO FINISH !!!!!! ---------\n");
        print("Collection size, 'userappconfig': " + userappTotal + ", 'userviewTotal': " + userviewTotal + ", 'instantchats': " + imTotal + ", 'userrooms': " + userroomTotal + ", 'filters': " + filterTotal);
    }

    print("\nStep 1: stream settings from table 'userappconfig'");
    var count = 0;
    db.getCollection("userappconfig").find({}).forEach(function(entry) {
        try {
            appWideViewConfigsMigration(entry);
        } catch (e) {
            if (debug) {
                print("userappconfig migration exception: " + e);
                printjson(entry);
            }
        }

        if (++count % 1000 == 0) {
            print("\tProgress: total records = " + userappTotal + ", finished " + count / 1000 + "k  \t(" + (count * 100 / userappTotal).toFixed(2) + "%)");
        }
    });

    count = 0;
    print("\nStep 2: stream settings from table 'userviewconfigs'");
    db.getCollection('userviewconfigs').find({config: {$exists: true, $ne: {}}}).forEach(function(entry) {
        try {
            if (entry.config != null && entry.viewId != null) {
                streamConfigMigration(entry);
            }
        } catch (e) {
            if (debug) {
                print("userviewconfigs migration exception: " + e);
                printjson(entry);
            }
        }
        if (++count % 1000 == 0) {
            print("\tProgress: total records = " + userviewTotal + ", finished " + count / 1000 + "k \t(" + (count * 100 / userviewTotal).toFixed(2) + "%)");
        }
    });
}

function ensureIMUserIdsIndex() {
    db.getCollection("instantchats").ensureIndex({"userIds": 1});
}

try {
    ensureStreamSettingsCollection();
    ensureIMUserIdsIndex();
    print("\n--------- Start data migration for stream settings ---------");
    migrateStreamSettings();
    print("\n--------- End of data migration for stream settings ---------");
    printjson({
        response: true,
        msg: "migration of user streamsettings succeeded.",
        data: null
    });

} catch (e) {
    printjson({
        response: false,
        msg: "migration of user streamsettings failed.",
        data: "Caught exception: " + e
    });
}
