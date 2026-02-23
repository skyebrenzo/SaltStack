/**
 * https://perzoinc.atlassian.net/browse/PLAT-11697 and https://perzoinc.atlassian.net/browse/SEC-3221
 * In SEC-886-new-field-externalOwned.js an empty stream was created without a type or id
 * causing pagination issues when listing streams.
 *
 * The stream is now longer created for new pods and with this script we remove it for existing pods.
 */

function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

try {
    var streams = db.getCollection("streams");
    // the empty stream does not have an id and a type but does have default fields set
    var criteria = {
        "streamId": null,
        "type": null,
        "crossPod": false,
        "externalOwned": false,
        "lastMessageTimeStamp": 0.0
    };
    var emptyStreams = streams.find(criteria);

    // to avoid unwanted changes we make sure we find only one emtpy stream
    if (emptyStreams.count() === 1) {
        streams.remove(criteria, { justOne: true });
        if (streams.findOne(criteria) === null) {
            success("Removed empty stream");
        } else {
            error("Failed to remove empty stream");
        }
    } else if (emptyStreams.count() === 0) {
        success("No empty stream to remove");
    } else {
        // This is an unknown situation we don't fail but we'd rather not do anything
        success("Found more than one empty stream, not removing them");
    }

} catch (e) {
    error("Caught exception: " + e);
}
