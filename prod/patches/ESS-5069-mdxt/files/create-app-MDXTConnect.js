function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name": "MDXT Connect",
    "description": "MDXT Connect Portal client for Symphony",
    "type": "sandbox",
    "appGroupId" : "MDXTConnect",
    "publisher" : {
      "name" : "MDX Technology"
    },
    "publishedDate" : NumberLong(new Date().getTime()),
    "createdBy" : "symphony",
    "domain": "symphony.demo.mdx.technology",
    "symphonyManaged" : true,
    "assets" : {
      "loadUrl" : "https://symphony.demo.mdx.technology/open/symphony/mdxtcps_ctrl.html",
      "iconUrl" : "https://symphony.demo.mdx.technology/open/symphony/icon_32x32.png"
    },
    "version" : "1.0.0",
    "latestVersion" : true,
    "deleted" : false,
    "settings" : {
      "enabled" : true,
      "install" : false,
      "visible" : true
    }
  });
}

function createNewApp() {
  var app = db.appsrepository.findOne({appGroupId: "MDXTConnect"});
  if (!app) {
    insertNewApp();
  } else {
    print("MDXT Connect already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
  printjson({"response": true, "msg": message, "data": null});
}

function validate() {
  var app = db.appsrepository.findOne({appGroupId: "MDXTConnect"});
  if (app) {
    success("MDXT Connect app is created successfully.");
  } else {
    error("Failed to create the MDXT Connect app.");
  }
}

createNewApp();
validate();
