function isGsPod() {
    var configArr = db.companyconfiguration.find({configurationType: "podInfo"},{"config.baseUrl":1, '_id':0});
    if (configArr.length() == 1 && configArr[0] && configArr[0].config && configArr[0].config.baseUrl) {
        var baseUrl = configArr[0].config.baseUrl;

        // valid values for baseUrl of GS pods for reference
//         var baseUrl = 'https://gs.symphony.com';
//         var baseUrl = 'https://gs-uat.symphony.com';

        if (typeof baseUrl === 'string' && baseUrl.match(/^https:\/\/gs(-uat)?\.symphony\.com$/)) {
            return true;
        }
    }
    return false;
}

function updateHelpText() {
    if (isGsPod()) {
        db.helptext.drop();
        db.helptext.insert({text : text});
        print("Inserted text: \n" + text);
    } else {
        print("This was not a GS pod, no action taken.");
    }
}

var text = "Need Help? Contact Technology Client Services:\n"
    + "- Via Desktop Assistant. Type HELP followed by your issue.\n"
    + "- Via Phone or Email, find contacts for your division (http://home.gs.com/technology.cs/pages/home)\n"
    + " \n"
    + "Learn more about Symphony (http://stayconnected.site.gs.com/ui/store/productDetail.xhtml?productCode=054c5a88-ad0b-44a1-897f-ea255c351555)";


updateHelpText();

printjson({
    response: true,
    msg: "GS help text script ok.",
    data: null
});
