db.getCollection('filters').find().forEach(function(doc){
    var ruleGroup=doc.ruleGroup;
    var error=false;
    if(ruleGroup){
        var rules=ruleGroup.rules;
        if(rules){
            error=false;
            for(var i=0; i<rules.length; i++){
                var rule=rules[i];
                var definitionType=rule.definitionType;
                var connectorId=rule.connectorId;
                if(definitionType.toUpperCase() === "KEYWORD" && connectorId.toLowerCase() === "lc")
                {
                    if(!rule.id.startsWith("?") || !rule.text.startsWith("?")){
                        error=true;
                    }
                }
                else if(definitionType.toUpperCase() === "KEYWORD" && connectorId.toLowerCase() === "tw")
                {
                    if(!(rule.id.startsWith("$") && rule.text.startsWith("$"))  &&   !(rule.id.startsWith("#") && rule.text.startsWith("#"))   ){
                        error=true;
                    }
                }
            }
        }
        else {
            error=true;
        }
    }
    else{
        error=true;
    }
    if(error){
        print(doc);
    }
})

