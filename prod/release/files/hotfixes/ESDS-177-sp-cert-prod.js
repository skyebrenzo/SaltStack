/**
 * This Mongo Migration Script will : 
 * - create the Mongo supportportalcertificate collection if it does not exist yet
 * - add/replace the provided certificate in the collection
  */

// Env shoud be dev, qa, uat or prod
var env = "prod";
// Cert cert value is environement specific
var certPemValue = cat('/data/utils/hotfixes/sp-prod');
// The certificate name depends on the env
var certname = "sp-" + env;

// nothing should be changed below this line

var COLLECTION_NAME = "supportportalcertificate";

var defaultCerts = [
    {
        certificate: certPemValue,
        name: certname,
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
    db.getCollection(COLLECTION_NAME).remove({ "name": certname });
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
    var certCount = db.getCollection(COLLECTION_NAME).find({ "name": certname, status: "ENABLED" }).count();

    if (certCount != 1) {
        return "Cert was not inserted "+certCount;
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