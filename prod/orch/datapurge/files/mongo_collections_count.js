var alldbs = db.getMongo().getDBNames();
for(var j = 0; j < alldbs.length; j++)
{
    var db = db.getSiblingDB(alldbs[j]);
    var collections = db.getCollectionNames();
    for(var i = 0; i < collections.length; i++){
      var name = collections[i];
      if(name.substr(0, 6) != 'system'){
          var c = db.getCollection(name).count() ;
          print(db + '  ' + name + '    ' + c );
      }
    }
}
