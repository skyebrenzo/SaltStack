var count = db.users_AC_3439.count();
var rolesReplaced = [{"id": "USER_PROVISIONING"},{"id": "SUPER_ADMINISTRATOR"},{"id": "ADMINISTRATOR"},
{"id": "L2_SUPPORT"},{"id": "L1_SUPPORT"},{"id": "COMPLIANCE_OFFICER"},{"id": "SUPER_COMPLIANCE_OFFICER"},
{"id": "CONTENT_EXPORT_SERVICE"}];

db.users_AC_3439.find().forEach(
    function(user){
        db.users.update({'userId': user.userId}, {$set: {'roles': user.roles}})
    }
)


function validate(){
    var replacedCount = db.users.count({$and: [{"roles": {$in: rolesReplaced}},{'username' : {$ne : 'keymanager'}}]})
    if(replacedCount == count){
        printjson({"success": true, "msg": "Successfully rolled back", "data": null});
        db.users_AC_3439.drop();
    } else {
        printjson({"success": false, "msg": "Did not roll back all roles correctly", "data" : "Expected " + count + " users roles replaced, found " + replacedCount})
    }
}

validate();
