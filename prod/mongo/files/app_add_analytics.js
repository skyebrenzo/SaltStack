function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Symphony Analytics",
    "appGroupId" : "symphonyanalytics",
    "assets" : {
      "loadUrl" : "https://analytics.symphony.com/controller.html",
      "iconUrl" : "https://analytics.symphony.com/icon.png"
    },
    "domain" : "analytics.symphony.com",
    "publisher" : {"name" : "Symphony"},
    "description" : "Symphony Analytics, powered by Domo.",
    "allowOrigins" : null,
    "authenticationKeys" : {
      "currentKey" : {
        "key" :
            "-----BEGIN PUBLIC KEY-----\nMIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAu7B2xlCFoTvDTu/i7frc\ncPk5DWOCAjoeK/SlH3o5TFuiuA685sY3dWB0yS/XaaufKNV3GjO128x1jpk8oFWH\nXggJlWoEBFG3ZqqixoE/+TRZVilVu9UQhgoIHJNc6kdPA/FoTSCWhbTismSLVaA3\nllVLvrnIIaV1VpqpKPJ5C25VMNvZKxsdq28qHes5Lz6kXhlmtbBGgwgO6N1FRGR7\njRlgdWBmzJHRPb+So+graUqio3QyCPPezg8hkPs31pxM7eso/DEobnwfvKMj4b6a\nAoxNgvRD81mNrDhbqY0/p9yaOkAoHTvsggDZWIR2a3U9VVbWUXLUhn0faTA/nYee\nnUEv9xtL1yrLTB39iab+LcyHPE0ZTYPoCHmR0BbxIQyk6+ZifCMt/I4uN50WDuma\nrWSZeyYa1y/1HXr3//oRVmkZZtdoZmW5QYHrBwOuQbcsneFZkmedJN4Lse8cZZ3e\nZ3ghT4uXFHOXrEnE7ZueL8TKhiWGb/HiK7cizzhzVc52AUYYcKj5mC0fBQTdJtoL\nUVOFlxSWkL3K+NG46xryZC+hVcuE8Pn5RqMp/Fm/4tvi850qmA8U4Ec4r+V1cK4C\nxw15AXg6KYqE/BnzIXozaqO/CaIO4I2fAXgWYLrkzowaxqlhVdSvQ5cccM4Eb9rQ\naNEpMF1Qr8qR6yPFP+e+CaECAwEAAQ==\n-----END PUBLIC KEY-----"
      }
    },
    "notification" : {
      "apiKey" : "dcadaf8603a16377cb0e90b660516913",
      "url" : "https://analytics.symphony.com/podInfo"
    },
    "symphonyManaged" : true,
    "version" : "1.0.0",
    "latestVersion" : true,
    "publishedDate" : NumberLong(new Date().getTime()),
    "deleted" : false,
    "settings" : {
      "enabled" : true,
      "install" : false,
      "visible" : false,
      "installDate" : null
    },
    "modifiedDate" : NumberLong(new Date().getTime()),
    "products" : [
      {"name" : "Standard", "type" : "default", "_id" : ObjectId()}, {
        "name" : "Premium",
        "sku" : "premium",
        "maxLicenses" : NumberInt(0),
        "type" : "premium",
        "usedLicenses" : NumberInt(0),
        "_id" : ObjectId()
      },
      {
        "name" : "Premium Plus",
        "sku" : "premiumplus",
        "maxLicenses" : NumberInt(2),
        "type" : "premium",
        "usedLicenses" : NumberInt(0),
        "_id" : ObjectId()
      }
    ]
  });
}

function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }

function createNewApp() {
  var symphonyanalytics =
      db.appsrepository.findOne({appGroupId : "symphonyanalytics"});
  if (!symphonyanalytics) {
    insertNewApp();
  } else if (symphonyanalytics.deleted) {
    deleteApp(symphonyanalytics._id);
    insertNewApp();
  } else {
    print("Symphony Analytics app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var symphonyanalytics =
      db.appsrepository.findOne({appGroupId : "symphonyanalytics"});
  if (symphonyanalytics) {
    success("Symphony Analytics app is created successfully.");
  } else {
    error("Failed to create the Symphony Analytics app.");
  }
}

createNewApp();
validate();
