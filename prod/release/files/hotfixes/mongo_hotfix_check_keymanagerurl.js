db.companyconfiguration.find({"configurationType" : "podInfo"}).forEach(function(podinfo) {
url = podinfo.config.keyManagerUrl;
pod = podinfo.config.baseUrl.split('/')[2].split('.')[0];
    
if (url) {
    printjson({response: true, msg: pod + ' :: ' + url, data: null});
} else {
    printjson({response: false, msg: pod + " :: Could not retrieve KeyManager url.", data: null});
}

});
