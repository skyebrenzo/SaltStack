/*
{
   "status":"OK",
   "document":{
      "cronKeeper":"1428675360383",
      "isOnboarded":"true",
      "layout":{
         "profile68856915689473":{
            "viewId":"profile68856915689473",
            "module":"profile",
            "userId":"68856915689473",
            "isPinned":false,
            "col":1,
            "row":1
         }
      },
      "leftnav":{
         "collapse":{  },
         "order":[  ]
      },
      "filters":{
         "filtersHeaderState":[
            {
               "streamId":"54c78fbde4b0e755f06b84fa",
               "collapsed":false
            }
         ]
      }
   }
}
 */

var defaults = {
    collapse: {},
    order: [],
    groups: {},
    hidden: []
};

var keys = [ 'collapse', 'order', 'groups', 'hidden' ];

function checkType(real, expected) {
    if (Array.isArray(real) && Array.isArray(expected)) {
        return true;
    }

    if (typeof real === typeof expected && real !== null) {
        return true;
    }

    return false;
}

db.clientdata.find().forEach(function(blob) {
    var doc = blob.document;

    if (!doc) {
        console.log('No document found for ID ' + doc._id);

        return;
    }

    var storageKey = blob.key;

    print('Checking data for storageKey ' + storageKey);

    if (!doc.leftnav) {
        print('--> No leftnav blob found for storageKey ' + storageKey);

        doc.leftnav = defaults;

        print('--> Saving new client data blob for storageKey ' + storageKey);
        db.clientdata.update({ _id: blob._id }, blob);
        print('--> Saved new client data blob for storageKey ' + storageKey);

        return;
    }

    var leftnav = doc.leftnav,
        changed = false;

    for (var i = 0; i < keys.length; i++) {
        var key = keys[i];

        if (!leftnav[key] || !checkType(leftnav[key], defaults[key])) {
            print('--> Found invalid ' + key + ' key for storageKey ' + storageKey);

            leftnav[key] = defaults[key];
            changed = true;
        }
    }

    if (!changed) {
        print('--> Nothing to do for storageKey ' + storageKey);

        return;
    }

    print('--> Saving new client data blob for storageKey ' + storageKey);
    db.clientdata.update({ _id: blob._id }, blob);
    print('--> Saved new client data blob for storageKey ' + storageKey);
});

