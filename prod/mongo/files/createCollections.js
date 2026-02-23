// to be executed within Mongo shell
//use maestro;
db.createCollection("rooms");
db.rooms.ensureIndex({ threadId: 1 }, { unique: true });

// Room membership
db.createCollection("userrooms");
db.userrooms.ensureIndex({ userId: 1, member: 1, threadId: 1, owner: 1, joinDate: 1 }, { unique: true });
db.userrooms.ensureIndex({ threadId: 1 }, { unique: false });

// Urge frontend to merge this collection with clientdata collection
db.createCollection("userviewconfigs");
db.userviewconfigs.ensureIndex({ viewId: 1, userId: 1, clientType: 1 }, { unique: true });
db.userviewconfigs.ensureIndex({ userId: 1, clientType: 1, pinnedChat: 1 }, { unique: false });

// Symphony users
db.createCollection("users");
db.users.ensureIndex({ userId: 1 }, { unique: true });
db.users.ensureIndex({ usernameNormalized: 1 }, { unique: true });
db.users.ensureIndex({ samlId: 1 }, { unique: false });
db.users.ensureIndex({ myCurrentThreadId: 1, active: 1 });
db.users.ensureIndex({ active: 1 }, { unique: false });
db.users.ensureIndex({ person: 1 }, { unique: false });
db.users.ensureIndex({ delegates: 1 }, { unique: false });
db.users.ensureIndex({ deactivationDate: 1}, { unique: false});
db.users.ensureIndex({ titleNormalized: 1 }, { unique: false });
db.users.ensureIndex({ deptNameNormalized: 1 }, { unique: false });
db.users.ensureIndex({ prettyNameNormalized: 1 }, { unique: false });
db.users.ensureIndex({ locationNormalized: 1 }, { unique: false });
db.users.ensureIndex({ firstNameNormalized: 1 }, { unique: false });
db.users.ensureIndex({ surnameNormalized: 1 }, { unique: false });
db.users.ensureIndex({ emailNormalized: 1 }, { unique: false });

// IM sessions
db.createCollection("instantchats");
db.instantchats.ensureIndex({ threadId: 1 }, { unique: true });
db.instantchats.ensureIndex({ userIdKey: 1 }, { unique: true });

// Channels, Followings, Keywords and user defined Filters
db.createCollection("filters");
db.filters.ensureIndex({ userId: 1, name: 1 }, { unique: true });
db.filters.ensureIndex({ filterType: 1, userId:1 });
db.filters.ensureIndex({ name: 1 });
db.filters.ensureIndex({ editable: 1 });
db.filters.ensureIndex({ "ruleGroup.rules.id": 1 });
db.filters.ensureIndex({ "ruleGroup.rules.connectorId": 1 });

db.createCollection("connectors");

// Reference table of versions of legal notices
db.createCollection("legalnotices");
db.legalnotices.ensureIndex({ key: 1, version: 1 }, { unique: true });

// Track history of "I Agree"
// HIGH WRITES - NEEDS TO BE IN A SEPARATE DATABASE TO AVOID LOCKING
db.createCollection("legalacknowledgements");
db.legalacknowledgements.ensureIndex({ userId:1, key:1 }, { unique: false });

// Super set of external entities followed by Symphony users. When a new document is inserted, an
// ADD notification is sent to the corresponding connector. When a document is removed (count drops
// to 0), a REMOVE notification is sent to the corresponding connector
db.createCollection("socialentity");
db.socialentity.ensureIndex({ connectorId: 1, entityId: 1, entityType: 1 }, { unique: true });

db.createCollection("leadershipfollowing");

db.createCollection("userappconfig");

db.createCollection("notificationsettings");
db.notificationsettings.ensureIndex({ userId: 1, threadId: 1, filterId: 1 }, { unique: true });

db.createCollection("failedoutput");
db.failedoutput.ensureIndex({ channelId: 1 }, { unique: false });

// HIGH WRITES - NEEDS TO BE IN A SEPARATE DATABASE TO AVOID LOCKING
// Track Compliance Portal sessions
db.createCollection("session");
db.session.ensureIndex({ sessionId: 1 }, { unique: true });

// HIGH WRITES - NEEDS TO BE IN A SEPARATE DATABASE TO AVOID LOCKING
// Generic KV store for all clients using the Symphony platform
db.createCollection("clientdata");
db.clientdata.ensureIndex({ key: 1 }, { unique: true });

// POTENTIALLY HIGH WRITES - CHECK WITH Serkan
db.createCollection("ssoreplayprevention");
db.ssoreplayprevention.ensureIndex({notOnOrAfter:1},{expireAfterSeconds:30});

// Pod info
db.createCollection("pod");

db.createCollection("userpassword");
db.userpassword.ensureIndex({"userId": 1}, {unique: true});

db.createCollection("filterpredefined");
db.filterpredefined.ensureIndex({ job: 1, asset_class: 1 }, { unique: false });

// reference table to track a channel's subscription
db.createCollection("channelsubscription");
db.channelsubscription.ensureIndex({ channelFilterId:1, subscriberUserId:1 }, { unique:true });
db.channelsubscription.ensureIndex({ subscriberId:1 });

// Auth info for firehose users
db.createCollection("firehoseuser");
db.firehoseuser.ensureIndex({ userId:1, secret:1 });

// HIGH WRITES - NEEDS TO BE IN A SEPARATE DATABASE TO AVOID LOCKIN
// Track dangling uploads that are not tied to any messages. Have a separate job to clean such files
db.createCollection("mediauploads");
db.mediauploads.ensureIndex({ filedId: 1 });

db.createCollection("blacklistedname");
db.blacklistedname.ensureIndex({ name_key: 1, name:1 });

db.createCollection("relay");

db.createCollection("companyconfiguration");

db.createCollection("sharedkey");
db.sharedkey.ensureIndex({ ownerId: 1 }, { unique: true });

db.createCollection("nonce");
db.nonce.ensureIndex({ ownerId: 1 }, { unique: true });
db.nonce.ensureIndex({at:1},{expireAfterSeconds:30});

db.createCollection("resetpasswordbyemailentries");
db.resetpasswordbyemailentries.ensureIndex({ expires: 1 }, { expireAfterSeconds: 30 });

db.createCollection("userimportreports");
db.userimportreports.ensureIndex({ reportId: 1 }, { unique: true });
db.userimportreports.ensureIndex({ creationDate: -1 });

db.createCollection("wrappedkeys");
db.wrappedkeys.ensureIndex({ userId: 1 }, { unique: false });
db.wrappedkeys.ensureIndex({ streamId: 1 }, { unique: false });
db.wrappedkeys.ensureIndex({ userId: 1, streamId: 1 }, { unique: true });

db.createCollection("wrappedkeys-hsm");
db.wrappedkeys.ensureIndex({ userId: 1 }, { unique: false });
db.wrappedkeys.ensureIndex({ streamId: 1 }, { unique: false });
db.wrappedkeys.ensureIndex({ userId: 1, streamId: 1 }, { unique: true });


//pubnub collection
db.createCollection("pubnubdata");
db.pubnubdata.ensureIndex({ userId: 1, deviceId: 1 }, { unique: true });
db.pubnubdata.ensureIndex({ userId: 1 }, { unique: false });
db.pubnubdata.ensureIndex({ deviceId: 1 }, { unique: false });

//AC-396
db.createCollection("entitlement");
db.entitlement.ensureIndex({ name: 1 }, { unique: true });

// SMS
db.createCollection("smschat");
db.smschat.ensureIndex({ userIds: 1 });

// this collection is used to track upgrades
db.createCollection("db_upgrades");

// distribution lists
db.createCollection("distributionlists");
db.distributionlists.ensureIndex({ "name": 1, "version": -1 }, { unique: true });
db.distributionlists.ensureIndex({ "name": 1 }, { unique: false });
db.distributionlists.ensureIndex({ "version": 1 }, { unique: false });
db.distributionlists.ensureIndex({ "memberId": 1 }, { unique: false });
db.distributionlists.ensureIndex({ "nameVersion" : 1 }, { unique: true });

db.createCollection("roomrequests");
db.roomrequests.createIndex({ userId : 1, streamId : 1 }, { unique : true });
db.roomrequests.createIndex({ streamId : 1, ignoredBy : 1 });

db.createCollection("following");

db.createCollection("keyword");
db.keyword.createIndex({keyword_normalized : 1}, {unique : false});

// flat list of precomuted (daily) keyword recommendation for users to provide fast lookup of users based on a given keyword
// Cal: Once keyword is restructured to be more graph like, this won't be necessary
db.createCollection("keywordrecommendation");
db.keywordrecommendation.ensureIndex({keyword: 1, validTo:1})

db.createCollection("aliases");
db.aliases.createIndex({ ownerId: 1, userId: 1 }, { unique: true });
db.aliases.createIndex({ ownerId: 1}, {unique: false});

db.createCollection("sharedkeys");

db.createCollection("accountsharedkeys");
db.accountsharedkeys.createIndex({ accountId: 1, keyId: 1 }, { unique: true });

db.createCollection("contentexportstate");
db.contentexportstate.createIndex({category : 1, clientId: 1}, {unique: true});
db.contentexportstate.ensureIndex({category: 1});
