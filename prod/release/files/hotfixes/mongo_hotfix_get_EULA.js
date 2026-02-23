db.legalnotices.find().forEach(function(notice) {
    var name = db.isMaster().primary.split('-')[0].toUpperCase();
    print(name + " :: " + notice.key + " - " + notice.text.substring(0,130));
});
