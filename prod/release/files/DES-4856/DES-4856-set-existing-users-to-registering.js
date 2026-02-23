var backupTable = "usersBackupDES4856";

// back up if write is true
if (write) {
    var allDocs = db.getCollection(backupTable).find({}).toArray();
    if (allDocs.length == 0) {
        db.users.copyTo(backupTable);
    }
}

// set the registrationStatus field for all users to REGISTERING if it isn't set or already REGISTERED
db.users.update({"registrationStatus": {$exists: false}},
    {$set: {"registrationStatus": "REGISTERING"}},
    {multi: true});


var isRegFieldSet = db.users.find().size() == db.users.find({"registrationStatus": {$exists: true}}).size();

// db.users.find({"registrationStatus": {$exists: true}}, {"registrationStatus": 1});

printjson({ "response" : isRegFieldSet, "msg" : "All users have registrationStatus field set", "data" : null });
