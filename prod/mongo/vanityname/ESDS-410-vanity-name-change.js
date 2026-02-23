var originalKeyManagerUrl = db.getCollection('companyconfiguration').find({'configurationType':'podInfo'}).toArray()[0].config.keyManagerUrl

function checkKeyManager(){
    var config = db.companyconfiguration.find({'configurationType':'podInfo'}).toArray()[0]

    var ret = config.config.keyManagerUrl.split(".")

    for(var i=0; i < ret.length; i++){

        if(ret[i] == "symphony"){
            return true
        }

    }

    return false
}

function checkSSO(){
    var config = db.companyconfiguration.find({'configurationType':'SSO'}).toArray()
    if(config != "") {
        return true
    }

    return false
}

function updateSSO(){
    db.getCollection('companyconfiguration').update({'configurationType':'SSO'}, { $set: { "config.symphony-acsurl": "https://" + newDomain + "/login/sso/acs"}})
}

function createBackup(){
        var backup = db.getCollection('companyconfiguration_vanity_BKP').find().toArray()+""
        if(backup != ""){
                db.getCollection('companyconfiguration_vanity_BKP').drop()
        }
        db.getCollection('companyconfiguration').copyTo("companyconfiguration_vanity_BKP")
}

function updateKeyManager(){
    db.getCollection('companyconfiguration').update( {'configurationType':'podInfo'}, { $set: { "config.keyManagerUrl": "https://"+ newDomain + "/relay" } })
}

function updateBaseUrl(){
    db.getCollection('companyconfiguration').update( {'configurationType':'podInfo'}, { $set: { "config.baseUrl": "https://"+ newDomain } })
}

function checkSymphonyDomain(){
    domainList = newDomain.split(".")
    for(var i = 0; i < domainList.length; i++){
        if(domainList[i] == "symphony"){
            return true
        }
    }
    return false
}

function addKeyManagerUrlForCEB(url){
    db.getCollection('companyconfiguration').update( {'configurationType':'podInfo'}, { $set: { "config.keyManagerUrlForCEB": url } })
}

function checkCompanyConfiguration(){
    var config = db.getCollection('companyconfiguration').find({'configurationType':'podInfo'}).toArray()[0]
    if (config.config.keyManagerUrl == "https://"+ newDomain +"/relay" &&
        config.config.baseUrl == "https://"+ newDomain
    ) {
        return true
    }
    return false
}

function success(message) {
    printjson({
        "response": true,
        "msg": message,
        "data": null
    });
}

function fail(data) {
    printjson({
        "response": false,
        "msg": "Failure",
        "data": data
    });
}

try {
    createBackup()
    if(checkSSO()){
        updateSSO()
    }
    updateBaseUrl()
    if(installKeyManager == "True"){
        updateKeyManager()

        if(!checkSymphonyDomain()){
            addKeyManagerUrlForCEB(originalKeyManagerUrl)
        } else {
            var url = "https://"+ newDomain + "/relay"
            addKeyManagerUrlForCEB(url)
        }
    }
    if(!checkCompanyConfiguration()){
        fail(data)
    }else{
        success("Success")
    }


} catch (e) {
    fail("Caught exception: " + e);
}