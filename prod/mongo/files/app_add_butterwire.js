function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Butterwire",
    "appGroupId" : "butterwire",
    "assets" : {
      "loadUrl" : "https://symphony.butterwire.com/",
      "iconUrl" : "https://symphony.butterwire.com/img/app.png"
    },
    "domain" : ".butterwire.com",
    "publisher" : {"name" : "Butterwire Limited"},
    "description" : "Multiply Your Equity Analyst Capacity",
    "allowOrigins" : "https://*.butterwire.com",
    "authenticationKeys" : {
      "currentKey" : {
        "key" :
            "-----BEGIN PUBLIC KEY-----\r\nMIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAxYNxyRKQs4kvt/gvxm8C\r\nrKbkF+aFrtyBuS3BB9Nr0c/ZFPpDPbZ2dKZMJjaLdxOY22qJ1L5vH5BytCCsCpOE\r\nxofjJCKeVRh9rvZxk/TPjYSqFoVKTuyG2ANuvtdn7BmDLgAZHeH8vTtDjSVYZGVI\r\n5rPxEg0qGBqq+qY42eBoX7qBPJ79ggCnO7UzWt4oJuWuPz2LS6mow499TsgQpshA\r\n6/NEfh827JSOKeaUpP3ZkPUneU5sJ295hMXd59r9sLg7WUSXVsuEe/UjakoIKE1R\r\nh+OL6Rc+tNOjdLuB4H7H86rvDMjhnZJo0NRmSt3C2BMNQ3/gW4jGc7oqr3+bnYze\r\nAUoROPd5Kokme0UP/U0wRBSj3bygPtKBOb4JJNkiX2ZonWxsnPjIfw4fgrFZO4kM\r\nw8KrKFMqatiWcZHa93B4hQgDbqW/nb2RA0oQcOPAzYXsuIpQkjecPgc7kdHSIXxH\r\nN+0o1gTlMB6r9OYPUShAIQ8tMjEny7nZq5tg1ncFLB7W3fvqD/M0RDU1hYCbsRxf\r\ntbZgl9oQoVGJC1juZ7uLNtU3Dsy94P4+rY6cpUl8JvlzL8ULpagJ52ZgNV3wd4Ky\r\nDJsmy+7Qm9Rvcl4rO98AtjeUxTO9TSUlCYsyce0tXlnLz1OAfzRX4mht6Fzq8DT6\r\nW8FUw34+KbOlaxZNkqLz3nECAwEAAQ==\r\n-----END PUBLIC KEY-----\r\n"
      }
    },
    "notification" : {
      "apiKey" : "7yGaKFJpeotwHPS5zts7hQC4vla",
      "url" : "https://api.butterwire.com/v1/webhooks/symphony"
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
    "modifiedDate" : NumberLong(new Date().getTime())
  });
}

function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }

function createNewApp() {
  var butterwire = db.appsrepository.findOne({appGroupId : "butterwire"});
  if (!butterwire) {
    insertNewApp();
  } else if (butterwire.deleted) {
    deleteApp(butterwire._id);
    insertNewApp();
  } else {
    print("Butterwire app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var butterwire = db.appsrepository.findOne({appGroupId : "butterwire"});
  if (butterwire) {
    success("Butterwire app created successfully.");
  } else {
    error("Failed to create the Butterwire app.");
  }
}

createNewApp();
validate();
