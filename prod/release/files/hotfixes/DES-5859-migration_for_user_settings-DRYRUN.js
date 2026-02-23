/**
 * Jira: https://perzoinc.atlassian.net/browse/DES-5859
 * Settings table schema: https://github.com/SymphonyOSF/SBE/blob/dev/settings-web/src/main/resources/swagger.yml
 * DES-5859 initial user settings migration
 * DES-7435 fixing migration issue where we were not setting field muteIM
 * ES-3646 fixing migration issue for GS Dataset
 */

var settings = "settings";

function ensureSettingsCollection() {
    if (db.getCollection(settings).exists() == null) {
        db.createCollection(settings);
        if (db.getCollection(settings).exists() == null) {
            throw "Failed to create collection " + settings
        }
    }
}

function getHotKey(userAppConfigEntry) {
    var result = "ALT+SHIFT";
    try {
        result = userAppConfigEntry.config.quickActionHotKey[0].toUpperCase();
    } catch (ignore) {}
    return result;
}

function getTimeDisplay(entry) {
    var result = "24HR";
    if (entry.config.show24HrTime == null) {
        result = "STANDARD";
    } else {
        switch (entry.config.show24HrTime) {
            case "24HrWithSecTime":
                result = "24HRWITHSECONDS"; break;
            case "StandardTime":
                result = "STANDARD"; break;
            default :
        }
    }
    return result;
}

function getActiveTheme(userAppConfigEntry) {
    var result = "GREY";
    try {
        result = userAppConfigEntry.config.activeThemeColor.toUpperCase();
    } catch (ignore) {}
    return result;
}

function getActiveMode(userAppConfigEntry) {
    var result = "DARK";
    try {
        if (userAppConfigEntry != null && userAppConfigEntry.config != null && userAppConfigEntry.config.activeTheme != null) {
            var theme = userAppConfigEntry.config.activeTheme.toUpperCase();
            if (theme.match(/^LIGHT/)) {
                result = "LIGHT";
            }
        }
    } catch (ignore) {}
    return result;
}

function getContrastMode(userAppConfigEntry) {
    var result = false;
    try {
        if (userAppConfigEntry != null && userAppConfigEntry.config != null && userAppConfigEntry.config.activeTheme != null) {
            var theme = userAppConfigEntry.config.activeTheme.toUpperCase();
            if (theme.match(/.*CONTRAST/)) {
                result = true;
            }
        }
    } catch (ignore) {}
    return result;
}

function getDesktopSettings(userId) {
    var result = {};
    var entry = db.getCollection('userappconfig').findOne({_id: userId});
    if (entry != null && entry.config != null) {
        try {
            result = {
                quickActionsHotKey: getHotKey(entry),
                timeDisplay: getTimeDisplay(entry),
                fontSize: entry.config.fontSize == null ? "NORMAL" : entry.config.fontSize.toUpperCase(),
                activeTheme: getActiveTheme(entry),
                activeMode: getActiveMode(entry),
                enableContrastMode: getContrastMode(entry),
                enableCondensedView: entry.config.enableCondensedView == null ? false : entry.config.enableCondensedView,
                muteIm: entry.config != null && entry.config.muteIM == true
            };
            if (entry.config.notificationsOn != null) {
                result.showToast = entry.config.notificationsOn == true;
            }
        } catch (ignore) {}
    }
    return result;
}

function getUserExceptions(exceptions) {
    if (exceptions == null || exceptions == "") {
        return null;
    }
    var userIds = exceptions.split(",");
    var result = [];
    userIds.forEach(function(userId) {
        a.push(new NumberLong(userId));
    });
    return result;
}

function getIOSSettings(userId) {
    var result = {quietMode: false};
    var entry = db.getCollection('pubnubnotificationsettings').findOne({userId: userId});
    if (entry != null) {
        try {
            result = {
                quietMode: true,
                scheduled: entry.startTime != null,
                startTime: entry.startTime == null ? null : entry.startTime,
                endTime: entry.stopTime == null ? null : entry.stopTime,
                userExceptions: getUserExceptions(entry.exceptions),
                streamExceptions: []
            };
        } catch (ignore) {
            return {}
        }
    }
    return result;
}

function getAccountSettings(userId) {
    var result = {};
    db.getCollection('userappconfig').find({_id: userId}).forEach(function (entry) {
        if (entry.config != null) {
            if (entry.config.sortLeftNavByUnread != null) {
                result["sortConversationsByUnread"] = entry.config.sortLeftNavByUnread;
            }
            if (entry.config.offlineNotifications != null) {
                var offlineNotifications = entry.config.offlineNotifications;
                if (offlineNotifications.notifyMentions != null) {
                    result["notifyMentionsViaEmail"] = offlineNotifications.notifyMentions;
                }
                if (offlineNotifications.notifyIMs != null) {
                    result["notifyIMsViaEmail"] = offlineNotifications.notifyIMs;
                }
            }
        }
    });
    return result;
}

function getDefaultStreamSettings(userId) {
    result = {
        im: {
            _id: null,
            isDefault: true,
            type: "IM",
            showToast : true,
            blinkToast : false,
            persistToast : false,
            toastColor : "#b5616a",
            playSound : false,
            notificationType : "BLINKING"
        },
        chatroom: {
            _id: null,
            isDefault: true,
            type : "CHATROOM",
            showToast : true,
            blinkToast : false,
            persistToast : false,
            toastColor : "#b5616a",
            playSound : false,
            notificationType : "NUMBERED"
        },
        signal: {
            _id: null,
            isDefault: true,
            type : "SIGNAL",
            showToast : true,
            blinkToast : false,
            persistToast : false,
            toastColor : "#b5616a",
            playSound : false,
            notificationType : "NUMBERED"
        }
    };

    var entry = db.getCollection('userappconfig').findOne({_id: userId});
    if (entry == null || entry.config == null) {
        return result;
    }

    var viewConfig = null;
    if (entry.config.appWideViewConfigs != null) {
        viewConfig = entry.config.appWideViewConfigs.DESKTOP;
    } else if (entry.config.config != null && entry.config.config.appWideViewConfigs != null) {
        viewConfig = entry.config.config.appWideViewConfigs.DESKTOP;
    }

    if (viewConfig != null) {
        if (viewConfig.IM != null) {
            result.im.showToast = viewConfig.IM.showNotification == true;
            result.im.blinkToast = viewConfig.IM.blink == true;
            result.im.persistToast = viewConfig.IM.persist == true;
            result.im.toastColor = (viewConfig.IM.notificationColor == null ? "#b5616a" : viewConfig.IM.notificationColor);
            result.im.playSound = viewConfig.IM.playSound == true;
            result.im.notificationType = viewConfig.IM.showStreamAlerts == true ? "BLINKING" : "NUMBERED";
        }
        if (viewConfig.CHATROOM != null) {
            result.chatroom.showToast = viewConfig.CHATROOM.showNotification == true;
            result.chatroom.blinkToast = viewConfig.CHATROOM.blink == true;
            result.chatroom.persistToast = viewConfig.CHATROOM.persist == true;
            result.chatroom.toastColor = (viewConfig.CHATROOM.notificationColor == null ? "#b5616a" : viewConfig.CHATROOM.notificationColor);
            result.chatroom.playSound = viewConfig.CHATROOM.playSound == true;
            result.chatroom.notificationType = viewConfig.CHATROOM.showStreamAlerts == true ? "BLINKING" : "NUMBERED";
        }
        if (viewConfig.CHANNEL != null) {
            result.signal.showToast = viewConfig.CHANNEL.showNotification == true;
            result.signal.blinkToast = viewConfig.CHANNEL.blink == true;
            result.signal.persistToast = viewConfig.CHANNEL.persist == true;
            result.signal.toastColor = (viewConfig.CHANNEL.notificationColor == null ? "#b5616a" : viewConfig.CHANNEL.notificationColor);
            result.signal.playSound = viewConfig.CHANNEL.playSound == true;
            result.signal.notificationType = viewConfig.CHANNEL.showStreamAlerts == true ? "BLINKING" : "NUMBERED";
        }
    }
    return result;
}

function migrateUserSettings() {
    var settingTable = db.getCollection(settings);
    print("\n--------- Start data migration for user settings ---------\n");
    var total = db.getCollection("users").count();
    var count = 0;
    db.getCollection("users").find({}).forEach(function(user) {
        try {
            if (user.userId != null && settingTable.findOne({_id: user.userId}) == null) {
            }
        } catch (e) {
            print("userId=" + user.userId + ", Caught exception: " + e);
        }
        if (++count % 1000 == 0) {
            print("\tProgress: total number of users = " + total + ", finished " + count + "\t(" + (count*100/total).toFixed(2) + "%)");
        }
    });
    print("\n--------- End of data migration for user settings ---------\n");
}

try {
    ensureSettingsCollection();
    migrateUserSettings();
    printjson({
        response: true,
        msg: "migration of user settings succeeded.",
        data: null
    });

} catch (e) {
    printjson({
        response: false,
        msg: "migration of user settings failed.",
        data: "Caught exception: " + e
    });
}
