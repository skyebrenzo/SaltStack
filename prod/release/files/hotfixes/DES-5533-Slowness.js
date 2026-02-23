function fix() {
  db.userappconfig.update( {}, { $unset: {
      "config.appWideViewConfigs.DESKTOP.FILTER.appWideViewConfigs":"",
      "config.appWideViewConfigs.DESKTOP.CHANNEL.appWideViewConfigs":"",
      "config.appWideViewConfigs.DESKTOP.IM.appWideViewConfigs": "",
      "config.appWideViewConfigs.DESKTOP.CHATROOM.appWideViewConfigs": "",
      "config.appWideViewConfigs.DESKTOP.FILTER.config": "",
      "config.appWideViewConfigs.DESKTOP.CHANNEL.config": "",
      "config.appWideViewConfigs.DESKTOP.IM.config": "",
      "config.appWideViewConfigs.DESKTOP.CHATROOM.config": "",
      "config.appWideViewConfigs.DESKTOP.FILTERS": "",
      "config.appWideViewConfigs.DESKTOP.CHANNELS": "",
      "config.appWideViewConfigs.DESKTOP.IMS": "",
      "config.appWideViewConfigs.DESKTOP.CHATROOMS": "",
    }}, { multi: true });

  db.userviewconfigs.update( {}, { $unset: {
      "config.config": "",
      "config.appWideViewConfigs": ""
    }}, { multi: true });
}

function validate() {
  var usrviewcfgcount = db.userviewconfigs.find({ "config.config": { $exists: true }}).count();
  var usrappcfgcount = db.userappconfig.find({ "config.appWideViewConfigs.DESKTOP.CHATROOM.appWideViewConfigs": {$exists: true}}).count();

  if( usrviewcfgcount == 0 && usrappcfgcount == 0 ) {
    printjson({ response: true, msg: "User View Config count & User App config count are OK.", data: null});
  } else {
    printjson({ response: false, msg: "PROBLEM.", data: "User View Config count: " + usrviewcfgcount + " User App config count: " + usrappcfgcount });
  }
}

fix();
validate();

