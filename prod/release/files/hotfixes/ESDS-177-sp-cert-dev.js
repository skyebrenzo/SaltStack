/**
 * This Mongo Migration Script will : 
 * - create the Mongo supportportalcertificate collection if it does not exist yet
 * - add/replace the provided certificate in the collection
  */


// Cert cert value is environement specific
var devCertPemValue = cat('/data/utils/hotfixes/sp-dev');
var devCertname = "sp-dev";
var qaCertPemValue = cat('/data/utils/hotfixes/sp-qa');
var qaCertname = "sp-qa";


// nothing should be changed below this line

var COLLECTION_NAME = "supportportalcertificate";

var defaultCerts = [
    {
        certificate: devCertPemValue,
        name: devCertname,
        createdAt: NumberLong(new Date().getTime()),
        status: "ENABLED"
    },
    {
        certificate: qaCertPemValue,
        name: qaCertname,
        createdAt: NumberLong(new Date().getTime()),
        status: "ENABLED"
    }
];

function createCollection() {
    db.createCollection(COLLECTION_NAME);
}

function collectionExists() {
    return db.getCollection(COLLECTION_NAME).exists();
}

function success(message) {
    printjson({
        "response": true,
        "msg": message,
        "data": null
    });
}

function fail(data) {
    var message = "Certificate not updated";

    printjson({
        "response": false,
        "msg": message,
        "data": data
    });
}

function createEnvDefaultCerts() {
    db.getCollection(COLLECTION_NAME).remove({ "name": devCertname });
    db.getCollection(COLLECTION_NAME).remove({ "name": qaCertname });
    db.getCollection(COLLECTION_NAME).save(defaultCerts);
}

function removeExistingCerts() {
    var deleteResult = db.getCollection(COLLECTION_NAME).remove({});
    return deleteResult.deletedCount;
}

function checkYourWork() {
    if (!collectionExists()) {
        return "Collection still does not exist";
    }
    var certCount = db.getCollection(COLLECTION_NAME).find({status: "ENABLED" }).count();

    if (certCount != 2) {
        return "Certs were not inserted "+certCount;
    }

    return "OK";
}

try {
    if (collectionExists()) {
        removeExistingCerts();
    } else {
        createCollection();
    }
    createEnvDefaultCerts();

    var checkResult = checkYourWork();
    if (checkResult === "OK") {
        success('DONE');
    } else {
        fail("Something went wrong : " + checkResult);
    }
} catch (e) {
    fail("Caught exception: " + e);
}
