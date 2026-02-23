function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Streetlinx",
    "appGroupId": "streetlinx-extension-app-prod",
    "description": "Streetlinx Directory Extension",
    "publisher": {"name": "Symphony LLC"},
    "assets" : {
      "loadUrl": "https://urldefense.com/v3/__https://members.streetlinx.com/symphony/controller__;!!JrOaqOcUag!OAxxCWZRBS0yCu11E82df81Me7iTSBczUqu8KN7uXwHTEAjmTHAdD-bIRrCBN1SaND3ilGwhpHaoW9-Mv-okzB4$ ",
      "iconUrl": "https://urldefense.com/v3/__https://members.streetlinx.com/images/favicons/favicon-192x192.png__;!!JrOaqOcUag!OAxxCWZRBS0yCu11E82df81Me7iTSBczUqu8KN7uXwHTEAjmTHAdD-bIRrCBN1SaND3ilGwhpHaoW9-MwcN7fIo$ "
    },
    "domain": "members.streetlinx.com",
    "permissions": [
        "GET_EXTENDED_USER_INFO"
    ],
    "authenticationKeys" : {
      "currentKey" : {
        "key" :
            "-----BEGIN PUBLIC KEY-----MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEA71w1T2QXgVr1jLjsLJjmGM90osN3D10v5QnZYanFdxYq4JM/iQBfa3zmdrnJm7F/M/ytJwt0cjHz5YcS13ONLeBka7GDJCwexayUuHgRd14TQyawOVhcONnID9/5EL4UWHkaiD0PLQDM+zF852CN4mPcst8sFOouPY3631Ft8skX91SgkqH3EFISTvqfY/FSo1+TXt07omKyWm/OQFP8otOvvTMdxPRHwGFCxIiENtUfUCyucOQbMmF4ovnt5IVzC2cTMFYgYcmLLW1SJkGEbrM29a5EFhny3ytfaM5RE9/uxcUcou7qq9PfUYfBYkmvDYyk0fD8qDyB9CfTjGV0NztR7ZsXOzctjXEGRMKT57S3l5lxGu8ny/dWid7EynrV8wCqDasfQuMC1C7JXU6J7mzyp3WSkvp2KCMFCv3CG2F1ctEGE9bmj9y18Gx/vWV1yWbUZIO7fCcPDcTeRjCMIwNgx4DPQw1DQG0KtrG0Ps8uIRQsCvYz3tBC5QC5TCfwew08GsxZ8E3fLasAXo9K8Dd6VtpbO+0KOPZdJi3RGZwr+SwO51JBrWPZBO3r0uDwHTAvPK50wA3W2C0qLZ6E/2XNEjQFr3+5/8e3I37NG4DRPvh+zDB+z7PZxu+TR6EZnZH/KLv+PnI2JJciD9PK2nZJIXCf+VCW8YkRXtHJqJMCAwEAAQ==-----END PUBLIC KEY-----"
      }
    },
    "notification": {
        "url": "https://urldefense.com/v3/__https://api.streetlinx.com/app/v1/symphony/notification__;!!JrOaqOcUag!OAxxCWZRBS0yCu11E82df81Me7iTSBczUqu8KN7uXwHTEAjmTHAdD-bIRrCBN1SaND3ilGwhpHaoW9-MWUzOPzQ$ ",
        "apiKey": "Streetlinx2022!"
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
  var streetlinx = db.appsrepository.findOne({appGroupId : "streetlinx-extension-app-prod"});
  if (!streetlinx) {
    insertNewApp();
  } else if (streetlinx.deleted) {
    deleteApp(streetlinx._id);
    insertNewApp();
  } else {
    print("Streetlinx app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var streetlinx = db.appsrepository.findOne({appGroupId : "streetlinx-extension-app-prod"});
  if (streetlinx) {
    success("Streetlinx app created successfully.");
  } else {
    error("Failed to create the Streetlinx app.");
  }
}

createNewApp();
validate();
