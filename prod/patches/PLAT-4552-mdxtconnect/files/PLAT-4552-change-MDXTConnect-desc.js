function update() {
    var app = db.appsrepository.findOne({appGroupId: "MDXTConnect"});
    if (app) {
        db.appsrepository.update({appGroupId: "MDXTConnect"},
            {$set:
                {"description": "Retrieve, display and share live data in real-time from your existing market data platform(s), and/or other applications, within Symphony"}
            });
    }

}

function validate() {
    var app = db.appsrepository.findOne({appGroupId: "MDXTConnect"});
    if (app) {
        if (app.description == "Retrieve, display and share live data in real-time from your existing market data platform(s), and/or other applications, within Symphony") {
            printjson({"response": true, "msg": "update MDXTConnect description succeed", "data": null});
        } else {
            printjson({"response": false, "msg": "update MDXTConnect description failed", "data": null});
        }
    } else {
        printjson({"response": true, "msg": "update MDXTConnect description bypassed - no MDXTConnect app", "data": null});
    }
}

update();
validate();
