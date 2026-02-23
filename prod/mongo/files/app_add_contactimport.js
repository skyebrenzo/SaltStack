function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Contact Import App",
    "appGroupId": "contactimport",
    "description": "Contact Import App",
    "publisher": {"name": "Symphony"},
    "assets" : {
      "loadUrl": "https://contactimport.bizops-bots.symphony.direct/controller.html",
      "iconUrl": "https://contactimport.bizops-bots.symphony.direct/SYM-App-icon.png"
    },
    "domain": "contactimport.bizops-bots.symphony.direct",
    "permissions": [
      "GET_USER_CONNECTIONS",
      "GET_EXTENDED_CONTACT_INFO",
      "GET_BASIC_USER_INFO",
      "REQUEST_USER_CONNECTIONS",
      "GET_EXTENDED_USER_INFO",
      "GET_BASIC_CONTACT_INFO",
      "CREATE_USER_STREAM",
      "SEND_MESSAGES",
      "ACT_AS_USER"
    ],
    "authenticationKeys" : {
      "currentKey" : {
        "key" :
        "-----BEGIN PUBLIC KEY-----MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAtIQ9jE/kR7C/kWMPvpdqJBHVGj4/JPyxvAXQB6NNGlP8/bDe7xvpUHB8f1TaBI7lVTOLhIF93fcv7BxhrgQcREojXZMdA48KJar+C1DzBmV9NGiVv2A13gDq6qI08gmTALpfoiBWCwDufs5630gPo38UqtHcC0kepREzceRr9XBAhj1Cy2lMyof1ZeBm+mVC+oVDXIFdYmTfT8IdtLNGlq06w2Hwy/OPZmYXPSRjdqNIwrfmhtz8/EnbKRlWeu0MlBDKbmp8ttz/hDXzh+d/+oTmmhyNPutii96J4dPUNLjPLdmd2lEzTgy+D6kNdItCycVvrofeCy1QrgmnnlKZuWfniu7yGo5LLs6HD2MqE6XHSsHgwDqUCRNZu9283bJ59O0DzpOKh0DlSMMyfKVG3cyk1e5kuZQqYuMiHEbpuTuqBonbjes5VeSZDcGEHnqhi+E3UA/ntPaVSjM1UMj8k0EyRppes5K8nvC/VH48BSX2YZm5F+rP+HKO5cHXSbfiSM1JRVhZFzxEQ/6/iw6K53gVhdYThXtyyWUJhukG0CsQSBaH+LSQ1BMe7bFV+v0xEcxiDHkmIySssanexv3COMx+E8GEe60ZKqeflEb7zc/FFAwpo8LZa+O5SGamBTVbVHL6jV6e41jYAtRNHzxJeeb8vZTvJOSK4dnk1Juom3kCAwEAAQ==-----END PUBLIC KEY-----"
      }
    },
    "notification": {
      "url": "https://contactimport.bizops-bots.symphony.direct/symphony/validate",
      "apiKey": null
    },
    "symphonyManaged" : true,
    "version" : "1.0.0",
    "latestVersion" : true,
    "publishedDate" : NumberLong(new Date().getTime()),
    "deleted" : false,
    "settings" : {
      "enabled" : true,
      "install" : true,
      "visible" : true,
      "installDate" : null
    },
    "modifiedDate" : NumberLong(new Date().getTime())
  });
}

function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }

function createNewApp() {
  var contactimport = db.appsrepository.findOne({appGroupId : "contactimport"});
  if (!contactimport) {
    insertNewApp();
  } else if (contactimport.deleted) {
    deleteApp(contactimport._id);
    insertNewApp();
  } else if (!contactimport.settings.install) { 
    // SRE-5617: reinstall if "install": false
    deleteApp(contactimport._id);
    insertNewApp();
  } else {
    print("Contact Import app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var contactimport = db.appsrepository.findOne({appGroupId : "contactimport"});
  if (contactimport) {
    success("Contact Import app created successfully.");
  } else {
    error("Failed to create the Contact Import app.");
  }
}

createNewApp();
validate();
