var retention = db.companyconfiguration.findOne({configurationType:"retention"});
var name = db.isMaster().primary.split('-')[0].toUpperCase();
if (retention != null) {
    var last = retention.config.lastAutoContentEndTime;
    print(name + " :: " + last);
} else {
    print(name + " :: NO retention setup.");
}
