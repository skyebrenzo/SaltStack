function insertNewApp() {
    db.appsrepository.insert({
      "_id" : ObjectId(),
      "name" : "Infront Analytics",
      "appGroupId" : "infrontApp",
      "assets" : {
        "loadUrl" : "https://visual.infrontanalytics.com/visual/SymphonyApp/controller.html",
        "iconUrl" : "https://software.infrontservices.com/SymphonyApp/icon.png"
      },
      "domain" : "visual.infrontanalytics.com",
      "publisher" : {"name" : "Infront"},
      "description" : "Infront Analytics app provides key data on listed companies and industry peers using innovative visuals and proprietary analysis tools.",
      "allowOrigins" : null,
      "authenticationKeys" : {},
      "notification" : {},
      "symphonyManaged" : true,
      "version" : "1.0.0",
      "certificate" : null,
      "latestVersion" : true,
      "publishedDate" : NumberLong(new Date().getTime()),
      "deleted" : false,
      "settings" : {
        "enabled" : false,
        "install" : false,
        "visible" : false,
        "installDate" : null
      },
      "modifiedDate" : NumberLong(new Date().getTime())
    });
  }
  
  function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }
  
  function createNewApp() {
    var infrontApp = db.appsrepository.findOne({appGroupId : "infrontApp"});
    if (!infrontApp) {
      insertNewApp();
    } else if (infrontApp.deleted) {
      deleteApp(infrontApp._id);
      insertNewApp();
    } else {
      print("InfrontApp app already in DB. skipping..... ");
    }
  }
  
  function error(message) {
    printjson({"response" : false, "msg" : message, "data" : null});
  }
  
  function success(message) {
    printjson({"response" : true, "msg" : message, "data" : null});
  }
  
  function validate() {
    var infrontApp = db.appsrepository.findOne({appGroupId : "infrontApp"});
    if (infrontApp) {
      success("InfrontApp app created successfully.");
    } else {
      error("Failed to create the InfrontApp app.");
    }
  }
  
  createNewApp();
  validate();
  