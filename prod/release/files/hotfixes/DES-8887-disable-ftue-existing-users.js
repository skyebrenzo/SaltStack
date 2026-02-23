var dataCount;
var modifiedUsers;

function update() {
    dataCount = db.getCollection('clientdata').count();
    db.getCollection('clientdata').update({}, {
        $set: { 'document.isOnboarded': true }
    }, {
        multi: true
    });
    modifiedUsers = db.runCommand({ getLastError: 1 }).n;
}

function validate() {
    if (modifiedUsers === dataCount) {
        printjson({
            response: true,
            msg: 'Modified isOnboarded for ' + modifiedUsers + ' of ' + dataCount + '.',
            data: null
        });
    } else {
        printjson({
            response: false,
            msg: 'Failed to modify document.isOnboarded for ' + (dataCount - modifiedUsers) + ' users.',
            data: null
        });
    }
}

update();
validate();
