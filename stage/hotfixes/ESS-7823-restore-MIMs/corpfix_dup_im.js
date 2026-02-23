var streams_backup = db.getCollection('streams_bk');
var current_streams = db.getCollection('streams');
var backup_members = db.getCollection('streammembership_bk');
var current_members = db.getCollection('streammembership');
var current_users = db.getCollection('users');
var cutoffDate = 1456873454000;
var insertedThreadIds = [];
var transformedThreadIds = [];
var totalNumberOfInsertedMemberships = 0;
var totalNumberOfTransformedMemberships = 0;
var streamsQuery = {type: {$in: ['IM','MIM']}, creationDate: {$lt: cutoffDate}, crossPod: false};
var isDryRun = false;

var nIM = 0, nTransformedIM = 0;

function corpCleanup() {
    
    print("Count of records in streams collection before : " + (current_streams).find().count());
    
    streams_backup.find(streamsQuery).forEach(insertMissingStream);
    
    print("Count of records in streams collection after : " + (current_streams).find().count());
    print("List of inserted thread Ids");
    insertedThreadIds.forEach(function(item) {
        print(item);
    });
    print("List of transformed thread Ids");
    transformedThreadIds.forEach(function(item) {
        print(item);
    });
    
    print(nIM + " IMs/MIMs were inserted.");
    print(nTransformedIM + " IMs/MIMs were transformed.");
    print("Total number of memberships inserted: " + totalNumberOfInsertedMemberships);
    print("Total number of memberships transformed: " + totalNumberOfTransformedMemberships);
}

function insertMissingStream(doc_from_backup) {
    var doc2 = current_streams.findOne({_id: doc_from_backup._id});
    if (doc2 == null) {
        
        try {
            var roomType = doc_from_backup.type;
            switch(roomType) {
                
                case "IM":
                case "MIM":
                    //do stuff
                    var doc_after_purge = current_streams.findOne({userIdKey:doc_from_backup.userIdKey});
                    if (doc_after_purge != null) {
                        // First insert old record
                        if (!isDryRun) {
                            current_streams.insert(doc_from_backup);
                        }
                        insertMembership(doc_from_backup);
                        insertedThreadIds.push(doc_from_backup.streamId);
                        nIM++;
                        // Then transform new record into Room
                        if (!isDryRun) {
                            var creatorPrettyNameStr = getCreatorPrettyName(doc_after_purge.creatorId);
                            current_streams.update({_id: doc_after_purge._id},
                            { $set: {
                                type: "ROOM",
                                name: "Recovery Converted IM" + nIM,
                                nameKey: "recoveryconvertedim" + nIM,
                                creatorPrettyName: ""+creatorPrettyNameStr,
                                description: "Recovery Converted IM" + nIM,
                                removalDateAfterLastMessage: NumberLong(1546456550786),
                                modifiedDate: doc_after_purge.creationDate,
                                podRestrictionList: [],
                                podDistributionHistory: [ NumberInt(1) ],
                                userIdKey: null
                                }
                            }
                            );
                            
                        }
                        transformMembership(doc_after_purge);
                        transformedThreadIds.push(doc_after_purge.streamId);
                        nTransformedIM++;
                    }
                    break;
            }
            
            
            
        }  catch (e) {
            print("Failed streamID:" + doc_from_backup.streamId);
            printjson({
                response: false,
                message: 'Error caught',
                data: 'Caught exception: ' + e });
        }
    };
}

function insertMembership(stream_document) {
        var rr = backup_members.find({streamId: stream_document.streamId});
        rr.forEach(function(docMem){
            if (!isDryRun) {
                current_members.insert(docMem);
            }
            totalNumberOfInsertedMemberships++;
        });
}    
function transformMembership(stream_document) {
        var rr = current_members.find({streamId: stream_document.streamId});
        rr.forEach(function(docMem){
            if (!isDryRun) {
                if (true == docMem.creator) {
                    docMem.owner = docMem.creator;
                    current_members.update({_id: docMem._id},
                    { $set: {owner: true}}
                    );
                }
            }
            totalNumberOfTransformedMemberships++;
        });
}
function getCreatorPrettyName(creatorId) {
    var doc_user = current_users.findOne({userId: creatorId});
    return doc_user.prettyName;
}

corpCleanup();
