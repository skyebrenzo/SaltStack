# ===========================================================================================
# Purpose:
# 1) clear all data in mongo and hbase (e.g. collections & tables)
# 2) reapply the data boostrap to mongo and hbase
# 3) reapply data migration scripts for mongo and hbase
# ===========================================================================================
include:
  # wipe mongo and hbase data
  - mongo.data_wipe
  - hbase.data_wipe

  # ===========================================================================================
  # boostrap - create hbase tables...and mongo collections
  # ===========================================================================================
  - pod.boot.hbase
  - mongo.create_collections

  # ===========================================================================================
  # update data in mongo and hbase
  # the schema 'version' for hbase is contained in a file and that file is deleted via hbase_data_version_file_delete
  # the schema 'version' for mongo is contained in mongo itself; this state is removed when all collections are dropped via mongo_data_wipe
  # ===========================================================================================
  - mongo.create_entities
  - mongo.create_keymanager
  - mongo.create_ceservice
  - release.mongo_scripts
  - release.hbase_scripts

