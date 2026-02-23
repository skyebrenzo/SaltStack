db.createCollection("releases")
db.releases.insert({db:"mongo",type:"current",version:"0-6-0",updated:NumberLong(new Date().getTime())})
db.releases.find({db:"mongo",type:"current"},{version:1,_id:0}).forEach(function(current){
    printjson(current);
})
