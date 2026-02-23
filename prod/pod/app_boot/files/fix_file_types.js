var fileTypesAllowed = db.pod.findOne({"FileTypesAllowed": {"$ne": null}});
var existingFileTypesAllowedConfig = db.companyconfiguration.findOne({"configurationType": "FileTypesAllowed"});
if (fileTypesAllowed != null && existingFileTypesAllowedConfig == null) {
    var fileTypesAllowedConfig = {
        "configurationType": "FileTypesAllowed",
        "config": {
            "FileTypesAllowed": fileTypesAllowed.FileTypesAllowed
        }
    };
    if (fileTypesAllowed.modifiedDate) {
        fileTypesAllowedConfig.modifiedDate = fileTypesAllowed.modifiedDate;
    }
    db.companyconfiguration.insert(fileTypesAllowedConfig);
    db.pod.remove({"FileTypesAllowed": {"$ne": null}});
}
