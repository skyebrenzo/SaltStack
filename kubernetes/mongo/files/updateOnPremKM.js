var km_url = "KM_URL";

function validate(print_resp, data) {
    url = true;
    var resp;
    data = typeof data !== 'undefined' ? data : null;
    db.companyconfiguration.find({"configurationType" : "podInfo"}).forEach(function(podInfo){
        err_msg = ""
        if(podInfo.config.keyManagerUrl !== km_url) {
            url = false;
            err_msg += "Keymanager url is not set to the right value. ";
        }

        resp = {"response": url,
            "msg": err_msg ? err_msg : "Keymanager url is correct.", "data":data}
        if (print_resp) {
            printjson(resp);
        }
    });
    return resp;
}

function update() {
    resp = validate();
    if( !resp.response ) {
        db.companyconfiguration.update({"configurationType" : "podInfo"},{$set:{"config.keyManagerUrl":km_url}});
    }
    validate(print_response = true, data = "Status before the update: " + resp.msg)
}


update();