var retention = db.companyconfiguration.findOne({configurationType:"retention"});
var name = db.isMaster().primary.split('-')[0].toUpperCase();
if (retention != null) {
    var last = retention.config.lastAutoContentEndTime;
    // 1437609600000 is Thu, 23 Jul 2015 00:00:00 GMT
    if ( last == 1437609600000 ) {
        db.companyconfiguration.update({_id:retention._id}, {$set: {"config.lastAutoContentEndTime" : NumberLong(5) }});
        db.companyconfiguration.update({_id:retention._id}, {$set: {"config.lastAutoContentEndTime" : NumberLong(1437696000000) }});
        print(name + " :: Updated retention.config.lastAutoContentEndTime.");
        var retention = db.companyconfiguration.findOne({configurationType:"retention"});
        print(name + " :: " + retention.config.lastAutoContentEndTime);
    }
} else {
        print(name + " :: NO update.");
}
