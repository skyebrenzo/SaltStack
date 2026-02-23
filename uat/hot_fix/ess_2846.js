function enableApps() {
	var hvstApp = db.appsrepository.findOne({appGroupId: "hvstApp"});
	var infrontApp = db.appsrepository.findOne({appGroupId: "infrontApp"});
	if (hvstApp) {
		db.appsrepository.update({"appGroupId": 'hvstApp'}, {"$set": {"settings.enabled": true }}, {"upsert": false});
	}
	if (infrontApp) {
		db.appsrepository.update({"appGroupId": 'infrontApp'}, {"$set": {"settings.enabled": true }}, {"upsert": false});
	}
}

function validate() {
	var hvstApp = db.appsrepository.findOne({appGroupId: "hvstApp"});
	var infrontApp = db.appsrepository.findOne({appGroupId: "infrontApp"});
	if (hvstApp) {
		if (!hvstApp.settings.enabled) {
			error("hvstApp is not enabled");
		} 
	} else {
		error("hvstApp is missing");
	}

	if (infrontApp) {
		if (!infrontApp.settings.enabled) {
			error("infrontApp is not enabled");
		} 
	} else {
		error("infrontApp is missing");
	}

	success("Both hvstApp and infrontApp is enabled");
}

function error(message) {
    printjson({"response": false, "msg": message, "data": null});
}

function success(message) {
    printjson({"response": true, "msg": message, "data": null});
}

enableApps();
validate();
