db.getMongo().setSlaveOk()
var str=db.sharedkey.findOne({"ownerId":db.users.findOne({"username": "ceservice"}).userId}).key.toString();
print('sharedKey=' + str.substring(11,str.length-2));
