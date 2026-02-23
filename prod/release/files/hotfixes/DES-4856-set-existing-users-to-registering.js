var backupTable = "users_DES-4856";

// back up if write is true
write = true
if (write) {
    var allDocs = db.getCollection(backupTable).find({}).toArray();
    if (allDocs.length == 0) {
        db.users.copyTo(backupTable);
    }
}

// set the registrationStatus field for all {person:true} users to REGISTERING if it isn't set
db.users.update({"person":true, "registrationStatus": {$exists: false}},
    {$set: {"registrationStatus": "REGISTERING"}},
    {multi: true});

// set the registrationStatus field for all {person:false} users (service accounts) to REGISTERED if it isn't set
db.users.update({"person":false, "registrationStatus": {$exists: false}},
    {$set: {"registrationStatus": "REGISTERED"}},
    {multi: true});

var isRegFieldSet = db.users.find().size() == db.users.find({"registrationStatus": {$exists: true}}).size();

// db.users.find({"registrationStatus": {$exists: true}}, {"registrationStatus": 1});

printjson({ "response" : isRegFieldSet, "msg" : "All users have registrationStatus field set", "data" : null });
