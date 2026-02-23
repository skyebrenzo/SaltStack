function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name": "EarlyBird Twitter",
    "description": "EarlyBird is the fully compliant Twitter app for finance professionals. Follow anybody on Twitter with complete anonymity to maintain your competitive edge, stay informed with our financial, economic and political collections, or use our artificial-intelligence powered financial SmartTracks to deep-dive into any asset when other news sources aren’t giving you the full story. There’s no Tweeting, no direct messaging, and all received Tweets are recorded for MiFID II compliance.",
    "type": "sandbox",
    "appGroupId" : "earlybird",
    "certificate":"-----BEGIN CERTIFICATE-----\nMIIFPzCCAycCAxAAAzANBgkqhkiG9w0BAQ0FADCBgzEVMBMGA1UEAxMMRUFSTFlC\nSVJEIENBMRUwEwYDVQQKEwxFQVJMWUJJUkQgQ0ExKDAmBgkqhkiG9w0BCQEWGWRh\nbm55QG1hcmtldGVhcmx5YmlyZC5jb20xDzANBgNVBAcTBkxvbmRvbjELMAkGA1UE\nCBMCTlkxCzAJBgNVBAYTAkdCMB4XDTE3MDUxMjE1NTY0NVoXDTI3MDUxMDE1NTY0\nNVowRTELMAkGA1UEBhMCR0IxCzAJBgNVBAgTAk5ZMRUwEwYDVQQKEwxFQVJMWUJJ\nUkQgQ0ExEjAQBgNVBAMTCWVhcmx5YmlyZDCCAiIwDQYJKoZIhvcNAQEBBQADggIP\nADCCAgoCggIBAL2qHDBg5W/JjFCz7Fpyrzb9FDU98kXD3w5VOavNE9FhXJ+XW9yz\nWjA2CT4p10C2pX2NL62mSf65ZQG7KRl/HkpeQ2CoDjol4DirBxyZ85SlUeNRmT0d\nzqcDaTkhpm2Q5VBD/k2pOH1HEj8wcq8yKcDI62vPELDjdBcZ28ci0d5A6QVFh6OX\np09UESfM2wTiwfcBmuCsf1PGY8j2Tk6tUORidIvykoF3WVkInp5JU7GoyNf0lAM3\n17CvASAAgP6VGpHcNesy4IwqkJTxB1RSXpHaLVN/PSiLQ+Mw5Ld8y57ek67Z4hRL\najeTXHjagc0LGjuvp/cwhOl9A3JAHqIueBe72RZnd/ZpeTZmGbTGN4Z8cdtFBX95\naUVXSc3WdD4n6sNrouY4426FMVfmPCV1QKsIGB1tirzmd53bxTM/BGJfy2dxTioF\nr7Bb48eZx5QoYj8Z4E+8m29MdJM78PplP3SIGgtDur9jXa1wTwD7ACDpWoigP64/\njqn+tuJpsBNWDC8JsFcHaMRDit2FJGtQ2UlZUv3KKH+qSAdlh3k5CDO1wGpIz8Xg\nLnPm6/9g4lJW381AiOnmXwIsYlCHzSHrqGaKxufHjmauMKzW3jZQB1DC7eoORR9N\n95KA62a3P4EZP8MqO4BtuSgM69lynuX4MI6awXAglkUFIe9GJk557dfLAgMBAAEw\nDQYJKoZIhvcNAQENBQADggIBAAZ3eTV+keqrdH7xhFtNY3ip3B0A9ffmSsJzrwX1\nk2uJAnE7jd/aJNLncvocbbjo8Y1MYIhJ7dVQjttzAGY28UeaVm2Fed2lAh0G19iW\nqs05KNPekT9UUlImVkKKrQv9yQ19btez7n3V458sE85L8ljJKXpsEUiGKCulrvlp\naBpIWIlTc1AZGq8ZjROAkJyxnh2H+mS+Pf6W7PdypuyDhnjTfsSIVCIlBvFIvfTa\n92uxzzkbVucw4IZMd7wSjty20oTak4vBY3w9iZuyQN2cYSm1SlfJ1wQfdX9+xCgp\ndilZ5RWvyoKmHO6IpXy+K502O+zakS9cUDDmkZvcGipsbG0lw2UdehzilnoPKiKJ\nzqRq8K6xnjXHaGXknPWT7GifGOru11JoluAgnNRLU6t3C2VGn2KKZPmn9TPKt3na\noL9AX0YIu3CcaAelLyLk4Q8sicQXzUbw2rgnBJEUN38RbtF2oDHk5QrRzIIqOc+m\nSfuTv8pKB33cU4AjiFtl3XXoBptn/fwNDOMgZGizX4JuZ3LsiVJqJSU1yvx+DCp0\nDaRY8sl+L/3KkiBcaqgD1QMSnfl6G0WtVdS225ZfQwSbQWEJQvPYBnJalxSt+f3X\noMiUFRw9G3smIYsRiCfUdgCZLPttSk7sEGQbjk1xeq582V//8b2OgNLjJdPmhBfa\niyi1\n-----END CERTIFICATE-----\n",
    "publisher" : {
      "name" : "EarlyBird Twitter"
    },
    "publishedDate" : NumberLong(new Date().getTime()),
    "createdBy" : "symphony",
    "domain": ".marketearlybird.com",
    "symphonyManaged" : true,
    "assets" : {
      "loadUrl" : "https://symphony.marketearlybird.com/symphonycontroller.aspx",
      "iconUrl" : "https://symphony.marketearlybird.com/SymphonyController/SymphonyEarlyBird32x32.png"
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
  var app = db.appsrepository.findOne({appGroupId: "earlybird"});
  if (!app) {
    insertNewApp();
  } else {
    print("EarlyBird Twitter already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
  printjson({"response": true, "msg": message, "data": null});
}

function validate() {
  var app = db.appsrepository.findOne({appGroupId: "earlybird"});
  if (app) {
    success("EarlyBird Twitter app is created successfully.");
  } else {
    error("Failed to create the EarlyBird Twitter app.");
  }
}

createNewApp();
validate();
