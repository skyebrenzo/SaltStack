var users = [
    "REPLACE_ME_WITH_USERNAME",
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
        if (hasUser(user)) {
            db.dropUser(user);
        } else {
            print("User " + user + " does not exist");
        }
    });
    success("Finished removing users");
} catch (e) {
    fail("Failed removing users with exception: " + e);
}