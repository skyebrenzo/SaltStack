var count = db.getCollection('users').find({'entitlement.name':'canCreatePublicRoom'}).count();
print(count);
