#!/usr/bin/env python

"""
    Execution:
        ./purge_elasticsearch.py
    Purpose:
        purge ELK indices for desired period
        removes indices more than <specified days>  old
"""

__author__ = 'Dragan Blagojevic'
__email__ = 'dragan.blagojevic@symphony.com'
__copyright__   = "Copyright 2016, Symphony"

import datetime
import json
import logging
import os
import requests
import socket
import sys
import time
from optparse import OptionParser

base_dir = "/var/log/notifications/purge_elasticsearch/"
if not os.path.exists(base_dir):
   os.makedirs(base_dir, 0755)

def main(argv):
    """
       This program is to delete all 2-week older historic logs as specified in
       the elk_index_urls.
       DO NOT DELETE ANY audit indexes.

    """

    parser = OptionParser()
    parser.add_option("-r", "--regular_days",
                      action="store", type="int", dest="regular_days",
                      default=60,
                      help="days to keep regular files")
    parser.add_option("-c", "--core_days",
                      action="store", type="int", dest="core_days",
                      default=60,
                      help="days to keep core files")
    parser.add_option("-m", "--max_allow_purging_seconds",
                      action="store", type="int", dest="max_length",
                      default=300,
                      help="max length of seconds to run purging process")
    (options, args) = parser.parse_args()
    regular_days = options.regular_days
    core_days = options.core_days
    max_length = options.max_length

    print "regular_days: %s" % regular_days
    print "core_days: %s" % core_days
    print "max_length: %s" % max_length

    dnow = datetime.datetime.now()
    now = dnow.strftime("%Y_%m_%d_%H_%M_%S")
    tag_start =  now + '_start'
    os.mknod(base_dir + tag_start)

    # figure out the date
    today = str(datetime.date.today())
    # start logging
    fn = base_dir + "es_purge"+today+".log"
    logging.basicConfig(filename=fn, level=logging.INFO)
    logging.info('Started')
    logging.info("Today's Date  "+today)
    # check host name
    current_host = socket.gethostname()
    # log initiation of run
    logging.info("Running Check on " + current_host)

    # set urls for ELK indices
    # DO NOT ADD AUDIT RELATED INDEXES FOR DELETION - THESE MUST BE KEPT
    elk_index_urls = { 'apache': {'url': '/apache/access_logs/', 'keepdays': regular_days},
                       'tomcat':{'url': '/tomcat/tomcat/', 'keepdays': core_days},
                       'hbase': {'url': '/hbase/hbase/', 'keepdays': regular_days},
                       'mongo': {'url': '/mongo/mongo/', 'keepdays': regular_days},
                       'solr': {'url': '/solr/solr/', 'keepdays': regular_days},
                       'zookeeper': {'url': '/zookeeper/zookeeper/', 'keepdays': regular_days},
                       'hadoop':{'url': '/hadoop/hadoop/', 'keepdays': regular_days},
                       'xpod': {'url': '/xpod/xpod/', 'keepdays': core_days},
                       'kafka': {'url': '/kafka/kafka/', 'keepdays': regular_days},
                       'symphony-client-logs': {'url': '/symphony-client-logs/symphony-client-logs/', 'keepdays': regular_days},
                       'symphony-client-events': {'url': '/symphony-client-events/symphony-client-events/', 'keepdays': regular_days},
                       'symphony-client-onprem': {'url': '/symphony-client-onprem/symphony-client-onprem/', 'keepdays': regular_days},
                       'catalina': {'url': '/catalina/catalina/', 'keepdays': core_days},
                       'nginxerror': {'url': '/nginxerror/nginxError/', 'keepdays': regular_days},
                       'nginxaccess': {'url': '/nginxaccess/nginxAccess/', 'keepdays': regular_days},
                       'logstash': {'url': '/logstash/logstash/', 'keepdays': regular_days},
                       'ops': {'url': '/ops/ops/', 'keepdays': regular_days},
                       'reporting': {'url': '/reporting/reporting/', 'keepdays': regular_days},
                       'integration_bridge_catalina': {'url': '/integration_bridge_catalina/integration_bridge_catalina/', 'keepdays': regular_days},
                       'integration_bridge_access_logs': {'url': '/integration_bridge_access_logs/integration_bridge_access_logs/', 'keepdays': regular_days},
                       'integration_bridge': {'url': '/integration_bridge/integration_bridge/', 'keepdays': regular_days},
                      }
      
    # iterate each log index ...
    for key in sorted(elk_index_urls.keys()):

        nnow = datetime.datetime.now()
        delta = nnow - dnow
        if delta.total_seconds() > max_length:
            break

        urlValue = elk_index_urls[key].get('url')
        keepdays = elk_index_urls[key].get('keepdays')
        # log the index
        logging.info ( key + " " + urlValue)

        # allocate 2-week older documents
        # log todays date
        today = datetime.date.today()
        # figure out <regular_days> earlier
        delta_days = datetime.timedelta(days=keepdays)
        logging.info("file-keep-days: %s" % keepdays)
        stringDate = str(today - delta_days)
        # log the date that's purged
        logging.info("Searching from " + stringDate)

        indexUrl = "http://127.0.0.1:9200/" + key
        try:
            indexChecker = requests.head(indexUrl, timeout=10)
        except Exception as e:
            logging.error("Exception occurred e:{} the index for {} is not available ...".format(e,key))
            continue

        # log the index url
        logging.info(indexUrl)
        # check that the index exists
        indexStatus = indexChecker.status_code
        logging.info(indexStatus)
        # if the index doesn't exist move on.
        if indexStatus != 200:
            logging.info(key + " Index not exist, move on to the next index")
            continue
        # if the index exists
        else:
            # check the timestamp on the index against our cutoff range
            data1  = '{"query" : {"range":{"@timestamp":{"lte":"' + stringDate + '"}}}}'
            data2  = '{"query" : {"range":{"timestamp":{"lte":"' + stringDate + '"}}}}'
            # set out countpoint in URL
            countUrl = "http://127.0.0.1:9200"+ urlValue + "_count"
            logging.info(countUrl)

            # call count
            r = requests.get(countUrl,data=data1)
            json_obj = r.json()

            #if json_obj['_shards']['failed'] > 0:
            #    print (" -- warning ! default at_timestamp does not exist for index %s, trying to use timestamp ..." % key)
            #    r = requests.get(countUrl,data=data2)
            #    json_obj = r.json()
            #    if json_obj['_shards']['failed'] > 0:
            #        print (" -- error ! neither timestamp exists for index %s ..." % key)
            #        continue

            logging.info( r.content)
            docCount = json_obj['count']
            logging.info(str(docCount) + "  " + key + " documents to be removed from the index")
            # set our delete call url
            deleteUrl = "http://127.0.0.1:9200"+ urlValue + "_query"
            logging.info(deleteUrl)

            # call delete of index
            if int(docCount) > 0:
                deleteRequest = requests.delete(deleteUrl,data=data1)
                logging.info(deleteRequest.content) 
                logging.info('completed deletion ...') 

                # set our optimize url call
                # call optimization of index for only change to avoid being stuck
                logging.info("Optimizing Index")
                optimizeUrl = "http://127.0.0.1:9200/"+ key + "/_optimize"
                logging.info(optimizeUrl)
                optimizeRequest = requests.post(optimizeUrl)
                logging.info(optimizeRequest.content)

            # use this specific return format fo ease parsing
            print "&" + str(docCount) + "@" + key + "&" 


    # log run ending
    logging.info(' Comleted log purging action !')
    now = datetime.datetime.now().strftime("%Y_%m_%d_%H_%M_%S")
    tag_stop =  now + '_stop'
    os.mknod(base_dir + tag_stop)
    sys.exit(0)

# main loop called
if __name__ == '__main__':
    main(sys.argv[1:])
