db.users.find( { $where: "this.username.toUpperCase() != this.usernameNormalized" } ).forEach(function(user) {
    user.usernameNormalized = user.username.toUpperCase();
    db.users.save(user);
});

function validate() {
    var count = db.users.find( { $where: "this.username.toUpperCase() != this.usernameNormalized" } ).count();
    printjson( {response: count == 0, msg: "User's with username != samlId", data:count} );
}

validate();
