var usersRoleToUpdate = []
var rolesToReplace = [{"id": "USER_PROVISIONING"},{"id": "SUPER_ADMINISTRATOR"},{"id": "ADMINISTRATOR"},
{"id": "L2_SUPPORT"},{"id": "L1_SUPPORT"},{"id": "COMPLIANCE_OFFICER"},{"id": "SUPER_COMPLIANCE_OFFICER"},
{"id": "CONTENT_EXPORT_SERVICE"}];

db.users.find({$and : [{'roles': { $in: rolesToReplace}}, {'username' : {$ne: 'keymanager'}}]}).forEach(
    function(user){
            db.users_AC_3439.insert(user);
            usersRoleToUpdate.push(user.userId);
        }
)

db.users.update({"userId" : {$in : usersRoleToUpdate}},{$pullAll: {"roles" : rolesToReplace}},{multi: true})

function validate(){
    var success = true;
    var msg = '';
    var data = null;
    var keyManagerUser = db.users.findOne({$and: [{'username' : 'keymanager'}, {'roles' : {$in : [{"id": "SUPER_ADMINISTRATOR"}]}}]})
    if(keyManagerUser == null){
        success = false;
        msg = "Key Manager must retain super administrator role. ";
    }

    var count = db.users.count({$and : [{"roles": {$in: usersRoleToUpdate}}, {'username' : {$ne: "keymanager"}}]});
    if(count > 0){
        success = false;
        msg += "Did not remove roles from all necssary users."
        data = count + " users";
    }

    if(success == true){
        msg = "Successfully removed roles"
    }

    printjson({"success": success, "msg": msg, "data": data});
}

validate();
