var users = [
    {
        user: "REPLACE_ME_WITH_USERNAME",
        pwd: "REPLACE_ME_WITH_PASSWORD",
        roles: [
            {role: 'root', db: "admin"},
            {role: 'executeEval', db: "admin"}
        ],
        writeConcern: {w: "majority", wtimeout: 5000}
    }
];

function hasUser(username) {
    var user = db.getUser(username);
    return (user != null);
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
    users.forEach(function (user) {
        if (!hasUser(user.user)) {
            db.createUser(user);
            print("Successfully created user " + user.user);
        } else {
            print("User " + user.user + " already exist");
        }
    });
    success("Finished creating users");
} catch (e) {
    fail("Failed creating users with exception: " + e);
}