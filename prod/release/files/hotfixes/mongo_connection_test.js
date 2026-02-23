
function testConnection() {

    try {
        db.streams.count()
        printjson({response: true, message: "test connection succeeded", data: null});
    } catch (e) {
        printjson({response: false, message: "test connection failed", data: e});
    }

}

testConnection();

