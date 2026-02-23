function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Smartkarma",
    "description" :
        "The Smartkarma network connects investment managers to an ecosystem of world leading analysts and a wealth of independent, unbiased research via a single monthly subscription starting $625/user. Its community of over 130 independent insight providers covers over 2,500 companies offering unconflicted, on the ground coverage in areas under-covered by traditional research providers, including emerging markets, small and mid-caps and in-depth, event-driven and IPO analysis. Its unique platform allows buy-side to directly connect with hundreds of analysts, ask follow-up questions, use data tools and avail premium services such as calls, meetings and models. The market changing business model caters to latest regulatory requirements, such as MiFID II and has been adopted by many of the largest asset managers around the world as an efficient solution to a complex problem.",
    "type" : "sandbox",
    "appGroupId" : "MMVZI4C0WCWKBNREVMKWM9LD5BM0VBNCVWYHSOFO",
    "publisher" : {"name" : "Smartkarma"},
    "publishedDate" : NumberLong(new Date().getTime()),
    "createdBy" : "symphony",
    "domain" : ".smartkarma.com",
    "symphonyManaged" : true,
    "assets" : {
      "loadUrl" : "https://symphonyapp.smartkarma.com/controller.html",
      "iconUrl" : "https://symphonyapp.smartkarma.com/icon_32x32.png"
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
  var smartkarma = db.appsrepository.findOne(
      {appGroupId : "MMVZI4C0WCWKBNREVMKWM9LD5BM0VBNCVWYHSOFO"});
  if (!smartkarma) {
    insertNewApp();
  } else if (smartkarma.deleted) {
    deleteApp(smartkarma._id);
    insertNewApp();
  } else {
    print("Smart Karma app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var smartkarma = db.appsrepository.findOne(
      {appGroupId : "MMVZI4C0WCWKBNREVMKWM9LD5BM0VBNCVWYHSOFO"});
  if (smartkarma) {
    success("Smart Karma app is created successfully.");
  } else {
    error("Failed to create the Smart Karma app.");
  }
}

createNewApp();
validate();
