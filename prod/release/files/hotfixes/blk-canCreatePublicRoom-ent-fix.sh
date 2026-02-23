db.getCollection('users').update({'entitlement.name':'canCreatePublicRoom'}, {$pull:{entitlement:{name:'canCreatePublicRoom'}}}, {multi:true});
