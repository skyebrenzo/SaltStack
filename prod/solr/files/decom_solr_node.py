#!/usr/bin/env python
#
# Name: decom_solr_node.py
#
# Description:
#
#    this script removes a replica node from a Solr Cluster
#
# Usage:
#
#    decom_solr_node.py <node_name>
#
#    decom_solr_node.py sym-qa22-qa-ause1-aha9
#

import sys
import requests
import xml.etree.ElementTree as ET

def process_xml(target_node, cluster_status_data):
  #tree = ET.parse('/tmp/solr_cluster_status.xml')
  tree = ET.parse(cluster_status_data)
  root = tree.getroot()

  #target_node = 'sym-qa22-qa-ause1-aha9'
  #print(root[1][0].tag)
  #print(root[1][0].attrib)
  #ET.dump(root[1][0])

  response = root[1]
  collections = response[0]

  for collection in collections:
    print('---------------------------------------------------------------------------------')
    collection_name = collection.get('name')
    print("collection: {}".format(collection_name))
    for shard in collection[0]:
      shard_name = shard.get('name')
      print("shard: {}".format(shard_name))
      for replica in shard[2]:
        replica_name = replica.get('name')
        node_name = replica[2].text
        print("replica_name: {}   node_name: {}".format(replica_name, node_name))
        if node_name.startswith(target_node):
          print("node_name: {}".format(node_name))
          print("replica_name: {}".format(replica_name))
          print("*** will delete {} ***".format(replica_name))
          remove_replica(collection_name, shard_name, replica_name)
      print

def remove_replica(collection, shard, replica):
  print("curl https://localhost:8883/solr/admin/collections?action=DELETEREPLICA&collection={}&shard={}&replica={}".format(collection,shard,replica))
  response = requests.get("https://localhost:8883/solr/admin/collections?action=DELETEREPLICA&collection={}&shard={}&replica={}".format(collection,shard,replica), verify=False)
  print(response)

def main():
  if len(sys.argv) >= 3:
    target_node = sys.argv[1]
    cluster_status_data = sys.argv[2]
    process_xml(target_node, cluster_status_data)
  else:
    print("Error: specify target node and cluster status data file")
    print
    print("{} <NODE> <DATA_FILE>".format(sys.argv[0]))
    print
    print("   NODE\t - name of target node to decommission")
    print("   DATA_FILE\t - path to solr cluster XML file")
    print

main()
