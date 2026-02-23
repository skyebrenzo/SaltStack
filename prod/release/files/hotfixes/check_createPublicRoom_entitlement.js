var str = db.isMaster().primary.split('-')[0].toUpperCase();
var found = false;
db.entitlement.find({name:"canCreatePublicRoom"}).forEach(function(ent) {
    found = true;
});
printjson({"response": found, "msg":str+" :: Check for existing canCreatePublicRoom Entitlement"});
