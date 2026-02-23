db.users.find( { $where: "this.username != this.samlId" } ).forEach(function(user) {
    user.username = user.samlId;
    db.users.save(user);
});

function validate() {
    var count = db.users.find( { $where: "this.username != this.samlId" } ).count();
    printjson( {response: count == 0, msg: "User's with username != samlId", data:count} );
}

validate();
