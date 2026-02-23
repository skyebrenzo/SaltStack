//var backupTable = "usersBackupDES4856";
//var usersTable = "users";
//
//var isRestored = true;
//
//// restore users, drop backup table
//if (db.getCollection(backupTable).find().size() > 0) {
//    db.users.remove();
//    db.getCollection(backupTable).copyTo(usersTable);
//    db.getCollection(backupTable).drop();
//    isRestored = db.users.find().size() > 0;
//}
//
//printjson({ "response" : isRestored, "msg" : "restored user collection from backup collection: " + backupTable, "data" : null });
