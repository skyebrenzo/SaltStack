var pubnub_publish_key = "REPLACE_ME_PUBNUB_PUBLISH_KEY";
var pubnub_subscribe_key = "REPLACE_ME_PUBNUB_SUBSCRIBE_KEY";

function validate(print_resp, data) {
    pkey = skey = true;
    var resp;
    data = typeof data !== 'undefined' ? data : null;
    db.companyconfiguration.find({"configurationType" : "podInfo"}).forEach(function(podInfo){
        err_msg = ""
        if(podInfo.config.pubnubPublishKey !== pubnub_publish_key) {
            pkey = false;
            err_msg += "Publish key is not set to the right value. ";
        }
        if(podInfo.config.pubnubSubscribeKey !== pubnub_subscribe_key) {
            skey = false;
            err_msg += "Subscribe key is not set to the right value.";
        }
        
        resp = {"response": pkey && skey, 
            "msg": err_msg ? err_msg : "Publish and Subscribe keys are correct.", "data":data}
        if (print_resp) {
            printjson(resp);
        }
    });
    return resp;
}

function update() {
    resp = validate();
    if( !resp.response ) {
        db.companyconfiguration.update({"configurationType" : "podInfo"},{$set:
            {"config.pubnubPublishKey":pubnub_publish_key,"config.pubnubSubscribeKey":pubnub_subscribe_key}});
    }
    validate(print_response = true, data = "Status before the update: " + resp.msg)
}


update();
