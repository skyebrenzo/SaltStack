var roles = [
    {
        role: "executeEval",
        privileges: [{
            resource: {anyResource: true},
            actions: ["anyAction"]
        }],
        roles: []
    }
];

function hasRole(rolename) {
    var role = db.getRole(rolename);
    return (role != null);
}

function success(message) {
    printjson({
        "response": true,
        "msg": message,
        "data": null
    });
}

function fail(message, data) {
    printjson({
        "response": false,
        "msg": message,
        "data": data
    });
}

try {
    roles.forEach(function (role) {
        if (!hasRole(role.role)) {
            db.createRole(role);
            print("Successfully created role " + role.role);
        } else {
            print("Role " + role.role + " already exist");
        }
    });
    success("Finished creating roles");
} catch (e) {
    fail("Failed creating roles with exception: " + e);
}