db.users.find({username:"twittercontentprovider"}).forEach( function(user) {
  var baseUrl;
  db.companyconfiguration.find({"configurationType" : "podInfo"}, {"config.baseUrl":true}).forEach( function(info) {
    baseUrl  = info.config.baseUrl;
  })
  var ddate_type = typeof user.deactivationDate;
  print(baseUrl + " :: " + ddate_type);
  if(ddate_type == "number") {
    user.deactivationDate = NumberLong(new Date().getTime());
    db.users.update({"userId": user.userId},user);
    print(baseUrl + " :: updated deactivationDate");
  } else {
    print(baseUrl + " :: nothing to update");
  }
});
