var name = db.isMaster().primary.split('-')[0].toUpperCase();
var ent = null;
db.companyconfiguration.find({"configurationType" : "podEntitlements"}).forEach(function(cc) {
        ent = cc;
})
printjson({ pod: name, podEntitlement : ent });
