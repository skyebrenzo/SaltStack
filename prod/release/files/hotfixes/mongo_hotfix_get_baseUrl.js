db.companyconfiguration.find({configurationType:"podInfo"}).forEach( function(conf) {
    baseUrl = conf.config.baseUrl;
    protocol = baseUrl.split(':')[0];
    print( (protocol == 'https' ? "OK :: " : "ERROR :: ") + conf.config.baseUrl);
});
