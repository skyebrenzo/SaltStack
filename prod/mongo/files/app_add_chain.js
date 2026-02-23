function insertNewApp() {
  db.appsrepository.insert({
    "_id" : ObjectId(),
    "name" : "Causal-Chain Search",
    "appGroupId" : "chain",
    "assets" : {
      "loadUrl" : "https://cchain.aws-utokyo.com/chain",
      "iconUrl" :
          "https://cchain.aws-utokyo.com/chain/assets/images/isid_sig_05.jpg"
    },
    "domain" : ".aws-utokyo.com",
    "publisher" : {"name" : "information services international-dentsu ltd"},
    "description" :
        "東京大学和泉研究室にて公開している、決算短信テキストより抽出した因果情報から因果チェーンを検索するサービスです。\\n使い方の説明は、 https://sites.google.com/socsim.org/izumi-lab/tools/causal-chain-search-usage を参照して下さい。",
    "allowOrigins" : "https://aws-utokyo.com",
    "certificate" : null,
    "notification" : {},
    "symphonyManaged" : true,
    "authenticationKeys" : {},
    "version" : "1.0.0",
    "latestVersion" : true,
    "publishedDate" : NumberLong(new Date().getTime()),
    "deleted" : false,
    "settings" : {"enabled" : false, "install" : false, "visible" : false}
  });
}

function deleteApp(id) { db.appsrepository.remove({"_id" : id}) }

function createNewApp() {
  var chain = db.appsrepository.findOne({appGroupId : "chain"});
  if (!chain) {
    insertNewApp();
  } else if (chain.deleted) {
    deleteApp(chain._id);
    insertNewApp();
  } else {
    print("Causal-Chain Search app already in DB. skipping..... ");
  }
}

function error(message) {
  printjson({"response" : false, "msg" : message, "data" : null});
}

function success(message) {
  printjson({"response" : true, "msg" : message, "data" : null});
}

function validate() {
  var chain = db.appsrepository.findOne({appGroupId : "chain"});
  if (chain) {
    success("Causal-Chain Search app is created successfully.");
  } else {
    error("Failed to create the Causal-Chain Search app.");
  }
}

createNewApp();
validate();
