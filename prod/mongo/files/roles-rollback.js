var roles = [
    "executeEval"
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
        if (hasRole(role)) {
            db.dropRole(role);
        } else {
            print("Role " + role + " does not exist");
        }
    });
    success("Finished dropping roles");
} catch (e) {
    fail("Failed dropping roles with exception: " + e);
}