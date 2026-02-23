print("Starting");


streamIdsString = [
["+xbhqUiCQmmNQDQ2d60TD3///oZ/dSH3dA==","71124658421791"],
["2+DUhO7TVdHNAylQCfeyuH///qCsYeY9dA==","71124658421797"],
["4wOWYsdqFmeF+qvsePXdCX///qCsSwRqdA==","71124658421797"],
["5S1f4Yi9fLWw4dcSmyZDRn///qCsaHw4dA==","71124658421797"],
["5yYNBf7f0RpZmPWaCutrFH///pk19wlbdA==","71124658422049"],
["6M4J/9ev3MYXF0sz/yA1A3///okeDpT+dA==","71124658423383"],
["6nRo/jXcWSfC0TH7xh+qGX///qCsX/vPdA==","71124658421797"],
["6okT0G9xI6kGj+S+49Zt7H///oc0QO4mdA==","71124658421795"],
["7MG2522tfmISgXMUQNhW+3///paH1LSudA==","71124658421835"],
["7oiRw8yPI2xmlMqI3TpdtX///pbF8nz8dA==","71124658421826"],
["44kG+ehAf14Z0totJn0aYn///qCsbmkXdA==","71124658421797"],
["AfSGLaYEXO81BxOwTKGqi3///qCscRMWdA==","71124658421797"],
["B1iG5I+dzPcnOLXStOaann///oc0Rf51dA==","71124658421795"],
["BFzX4XzesTNndEFRX0v9K3///p+Q4PrkdA==","71124658421797"],
["BOcdnXA9fXf0PLWe3ew6ZX///p/N7A+0dA==","71124658421789"],
["G34jEsrpJy09PsoZ9oWj2X///oSG1crydA==","71124658422239"],
["IOsLBxsuzuxG8212MzOhun///qCsXpB3dA==","71124658421797"],
["JVePcRmxJpUzypRtdcz8g3///oh2T2hDdA==","71124658424122"],
["Jkbv/UMUlaJ6HXKWY7oj2X///ohsUrEudA==","71124658424130"],
["MDqGZqbH9Gs3eJBveFQxKn///oebHMa0dA==","71124658423895"],
["MfOZ9yppxJ7F1efAUxyBIX///qCsdZjjdA==","71124658421797"],
["N17t7Onk0FAhPVrRjDg2On///qCsf6ImdA==","71124658421797"],
["O7dVeTUHqfPoHc1hkfHsEn///o73/o3vdA==","71124658422379"],
["PLuGi/VTuREcM/Os+YTzm3///pPuUNjtdA==","71124658421798"],
["Sz0iGNjDG48cBo5p32DTyX///paIkB2KdA==","71124658421835"],
["UP3qh3vOq0iF8hOBieA65X///pRhfX/UdA==","71124658421797"],
["Wwt07tEan4VUO7OlSleE93///pepGgf7dA==","71124658421827"],
["Y7FnqXa3l2thAemwOgkYKH///odYeyaHdA==","71124658421795"],
["ZUCVNxof8Mu6lhgoNp6urX///qCsd0KBdA==","71124658421797"],
["cQOXyRapZIlfFKs7F2zMYX///oh2RpkbdA==","71124658424122"],
["fkUAlNay3h+7RpANxyXEMX///qCsal0DdA==","71124658421797"],
["gwKZkZ9x9XrYKfDGDE3wFH///odYKIRDdA==","71124658421795"],
["hJJ3I/uJEnvUx0BLH2VaHH///ohNTJi0dA==","71124658424130"],
["iUc2P8zIZhFITKgwwodJO3///qCsbA2+dA==","71124658421797"],
["j/0+j2Cxb2GX17MJ30vvYn///pXZqWv9dA==","71124658421795"],
["kEzW020AEuy6BWJqxdNkj3///pmCrcI0dA==","71124658421797"],
["nNvV2OjYDB9/A3g1YF0eKn///pjiC78+dA==","71124658421789"],
["nUsFT1446aHs5HJtEBv4MX///ogD/MW7dA==","71124658424130"],
["rK2BIfa8S1GSsDDlifBiYn///oc0P+SzdA==","71124658421795"],
["rj+abrPDn2ecU2AzyQX5sX///qCrq+VKdA==","71124658421797"],
["y2ZVkpS98XhEoolc3NVbZH///o8/Ps2zdA==","71811853189321"],
["yqUCIpd/jl27STksKiNMVX///pP0s0SudA==","71124658421798"],
];

for (var i = 0; i < streamIdsString.length; i++){
   print("Next Stream ------");

    try {
        // streamIdString = streamIdsString[i]//.replace("___", "///") + "==";
        var pair = streamIdsString[i];
        var streamIdString = pair[0];
        var uid = pair[1];
        print("==>streamId: " + streamIdString + " userId: " + uid);

        // stream = db.getCollection('streams').findOne({streamId: BinData(0, streamIdString)})
        // print("  streamId: " + streamIdString + " active:" + stream.active);

        if ( db.streams.findOne({ streamId: BinData(0, streamIdString)}) ) {

            db.streams.update({ streamId: BinData(0, streamIdString)}, {  $set: { active:true } });
            updatedStream = db.streams.findOne({ streamId: BinData(0, streamIdString)} );

            print("  streamId: " + streamIdString + " after update, active: " + updatedStream.active);

            if( db.streammembership.findOne({"streamId" : BinData(0, streamIdString), "userId":NumberLong(uid)}) ) {
               db.streammembership.update({"streamId" : BinData(0, streamIdString), "userId": NumberLong(uid)}, {$set : {"owner": true, "member": true}});
               updatedMembership = db.streammembership.findOne({"streamId" : BinData(0, streamIdString), "userId": NumberLong(uid)} );
               print("  membership streamId: " + streamIdString + " member / owner:  " + updatedMembership.member + " / " + updatedMembership.owner);
            }
        }
    } catch (err) {
        print(" streamId: " + streamIdString + " couldn't process, error:" + err);
    }

}

print("Finished");
