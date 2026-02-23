#db.session.remove({});
var count = db.session.count();
if (count == 0) {
  printjson({result:true, msg: "Session collection is empty"});
} else {
  printjson({result:false, msg: "Session collection is NOT empty. Sessions number: " + count});
}
