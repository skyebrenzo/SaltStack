var runScript = function() {
    var dateNow = (new Date()).toISOString();

    var record = function(event) {
        var json = JSON.stringify(event);
        print(json);
    };

    var guid = function() {
        var d = Date.now();

        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
            var r = (d + Math.random() * 16) % 16 | 0;
            d = Math.floor(d / 16);
            return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
        });
    };

    var createInboxOpenClosedEvent = function(userId, inboxSettings){
        return {
            eventId: inboxSettings.showInbox ? "INBOX_OPENED" : "INBOX_CLOSED",
            timestamp: dateNow,
            userId: userId,
            version: 1,
            messageId: guid(),
            principal: "SBE_GENERATED",
            context: {
                library: {
                    name: "mongo_snapshot_SBE_GENERATED",
                    version: 1
                }
            }
        };
    };

    var createInboxSettingConfig = function (userId, inboxSettings) {
        return {
            eventId: "INBOX_UPDATED_SETTINGS",
            timestamp: dateNow,
            userId: userId,
            version: 1,
            messageId: guid(),
            principal: "SBE_GENERATED",
            properties: {
                showIM: inboxSettings.showIM,
                showRoom: inboxSettings.showRoom
            },
            context: {
                library: {
                    name: "mongo_snapshot_SBE_GENERATED",
                    version: 1
                }
            }
        };
    };

    db.getCollection('settings').find({'InboxSettings.showInbox': {$exists: true}}, {_id: 1, InboxSettings: 1}).forEach(function(setting){
        var userId = setting._id + 0; // + 0 to convert from NumberLong to int
        var inboxSettings = setting.InboxSettings;
        record(createInboxOpenClosedEvent(userId, inboxSettings));
        record(createInboxSettingConfig(userId, inboxSettings));
    });

    db.getCollection('scriptexecutionhistory').insert({name: "INBOX_ANALYTICS", timestamp: dateNow});
};

if (db.isMaster().ismaster && db.getCollection('scriptexecutionhistory').findOne({name: "INBOX_ANALYTICS"}) == null) {
    runScript();
}