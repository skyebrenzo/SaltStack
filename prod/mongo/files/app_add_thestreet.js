function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "TheStreet – Investing and Financial News",
    "description" :
        "TheStreet provides investors with an insider’s edge with financial news, market data, stock analysis and investing commentary from our experts on Wall Street and beyond.",
    "type" : "sandbox",
    "appGroupId" : "theStreet",
    "publisher" : {"name" : "TheStreet – Investing and Financial News"},
    "publishedDate" : NumberLong(new Date().getTime()),
    "createdBy" : "symphony",
    "domain" : ".thestreet.com",
    "symphonyManaged" : true,
    "assets" : {
      "loadUrl" : "https://symphony.thestreet.com/controller.html",
      "iconUrl" :
          "https://s3.amazonaws.com/prod-tst-static/assets/all/logo/32.png"
    },
    "version" : "1.0.0",
    "latestVersion" : true,
    "deleted" : false,
    "settings" : {
      "enabled" : false,
      "install" : false,
      "visible" : true,
      "installDate" : null
    },
    "modifiedDate" : NumberLong(new Date().getTime())
  });
}

function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }

function createNewApp() {
  var thestreet = db.appsrepository.findOne({appGroupId : "theStreet"});
  if (!thestreet) {
    insertNewApp();
  } else if (thestreet.deleted) {
    deleteApp(thestreet._id);
    insertNewApp();
  } else {
    print("The Street app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var thestreet = db.appsrepository.findOne({appGroupId : "theStreet"});
  if (thestreet) {
    success("The Street app is created successfully.");
  } else {
    error("Failed to create the The Street app.");
  }
}

createNewApp();
validate();
