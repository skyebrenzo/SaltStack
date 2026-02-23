var scriptExecutionFlagName = "XPOD_ENTITLEMENT_ANALYTICS";

var runScript = function () {
    var dateNow = (new Date()).toISOString();

    var record = function (event) {
        var json = JSON.stringify(event);
        print(json);
    };

    var guid = function () {
        var d = Date.now();

        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
            var r = (d + Math.random() * 16) % 16 | 0;
            d = Math.floor(d / 16);
            return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
        });
    };

    var createEntitlementEvent = function (user) {
        var userId = user.userId + 0;
        var ret = {
            event: "ENTITLEMENT_UPDATED",
            timestamp: dateNow,
            properties: {
                version: 1
            },
            userId: userId + "",
            messageId: guid(),
            context: {
                library: {
                    name: "mongo_snapshot_SBE_GENERATED",
                    version: 1
                }
            }
        };
        user.entitlement.forEach(function (anEntitlement) {
            if (anEntitlement) {
                ret.properties[anEntitlement.name] = anEntitlement.value;
            }
        });
        return ret
    };

    db.getCollection('users').find().forEach(function (user) {
        record(createEntitlementEvent(user));
    });

    db.getCollection('scriptexecutionhistory').insert({
        name: scriptExecutionFlagName,
        timestamp: dateNow
    });
};

if (db.isMaster().ismaster && db.getCollection('scriptexecutionhistory').findOne({name: scriptExecutionFlagName}) == null) {
    runScript();
}
