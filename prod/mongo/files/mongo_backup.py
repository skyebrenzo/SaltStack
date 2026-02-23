#!/usr/bin/env python
# -*- coding: utf-8 -*-
'''
    mongo backup script
'''

__author__ = 'Matt Joyce'
__email__ = 'matt.joyce@symphony.com'
__copyright__ = 'Copyright 2018, Symphony'

import argparse
import datetime
import gzip
import logging
import logging.handlers
import os
import shutil
import socket
import ssl
import subprocess
import sys
import tarfile
import time

from pymongo import MongoClient
from pymongo.read_preferences import ReadPreference


# setting up log file
logpath = '/data/logs/mongo-backup.log'
logging.basicConfig(filename=logpath, level=logging.WARNING, format='%(asctime)s %(message)s')
logger = logging.getLogger("mongo_backup")
handler = logging.handlers.RotatingFileHandler(logpath, maxBytes=13107200, backupCount=5)
logger.addHandler(handler)
logger.debug("instantiated mongo_backup logger")


class BackupMongo():

    def __init__(self, interval):
        ''' class instantiation '''
        self.logger = logging.getLogger("mongo_backup")
        self.interval = int(interval)
        self.hostname = socket.gethostname()
        # OLD SETTING : TodayDate=`date +"%Y%m%d%H%M"`
        self.datetime = datetime.datetime.utcnow().strftime("%Y%m%d%H%M")
        self.now = time.time()
        self.file_path = "/data/backups/mongo/dump/"
        self.file_name = self.hostname + '-' + self.datetime
        self.mongo_bin_path = "/opt/mongo/bin/"
        self.logger.debug("instantiated BackupMongo class")

    def check_mongo(self):
        ''' check to see if mongo is up '''
        client = MongoClient(self.hostname,
                             ssl=True,
                             ssl_cert_reqs=ssl.CERT_NONE,
                             read_preference=ReadPreference.SECONDARY_PREFERRED)
        self.logger.debug("attempting to connect to mongo host: %s" % (self.hostname))
        db = client.maestro
        isMaster = db.command('isMaster')
        self.logger.debug("isMaster: %s" % str(isMaster))
        stuff = db.command("dbstats")
        size = stuff['dataSize'] / 1024 / 1024
        return size

    def diskavail(self, parts):
        ''' check available diskspace for a path '''
        statfs = os.statvfs(parts)
        available = (statfs.f_bavail * statfs.f_frsize) / 1024
        total = (statfs.f_blocks * statfs.f_frsize) / 1024

        used = 0.0
        total = float(total)
        available = float(available)
        used = (available / total) * 100
        used = int(used)
        used = 100 - used
        self.logger.debug("diskavail(%s): available: %s, used: %s" % (parts, str(available), str(used)))
        return available

    def gzip_file(self, filepath):
        ''' gzip a file '''
        with open(filepath, 'rb') as orig_file:
            with gzip.open(filepath + '.gz', 'wb') as zipped_file:
                zipped_file.writelines(orig_file)
        return True

    def check_compression(self):
        ''' check to see if file is compressed '''
        # see http://www.garykessler.net/library/file_sigs.html
        magic_dict = {
            "\x1f\x8b\x08": "gz",
            "\x42\x5a\x68": "bz2",
            "\x50\x4b\x03\x04": "zip"
        }

        max_len = max(len(x) for x in magic_dict)

        with open(self.file_path) as file_handle:
            file_start = file_handle.read(max_len)
        for magic, filetype in magic_dict.items():
            if file_start.startswith(magic):
                return True
        return False

    def compress(self):
        ''' compress and archive backup path to file '''

        # check available disk space
        available = self.diskavail(self.file_path)
        # check file size
        statinfo = os.stat(self.file_path + self.file_name)
        filesize = statinfo.st_size / 1000
        # if filesize too large raise exception
        if (filesize > available):
            self.logger.warn("%s is greater than %s" % (str(filesize), str(available)))
            raise Exception("%s too large to be compressed" % (self.file_name))

        # compress the archive
        self.logger.debug("plenty of room to compress... beginning compression")
        os.chdir(self.file_path)
        cmd = ['tar', 'czf', self.file_path + self.file_name + ".tar.gz", self.file_name]
        output = subprocess.check_output(cmd).decode("utf-8").strip() 
        self.logger.debug(output)
        self.logger.debug("compression task completed")

        return True

    def export(self):
        ''' export mongo database to path '''

        # check to see that mongo is up and somewhat okay
        try:
            mongo_size = self.check_mongo()
            self.logger.info("mongo db size: %s" % (str(mongo_size)))
        # if it's not raise an exception
        except Exception as err:
            self.logger.warn("exception in check_mongo(): %s" % (err))
        self.logger.debug("mongo appears to be up")

        # check disk availability before we dump
        available = self.diskavail(self.file_path)
        self.logger.debug("Available disk: %s" % (str(available)))
        # if not enough space raise exception
        if available < mongo_size:
            raise Exception("mongo db size (%s) is greater than available disk space (%s)!" % (str(available), str(mongo_size)))
        self.logger.info("enough disk available to dump mongo database.")
        # begin mongodump procedure
        self.logger.debug("attempting mongo dump...")
        command = self.mongo_bin_path + 'mongodump --ssl --host ' + self.hostname + ' --out ' + self.file_path + self.file_name
        self.logger.debug("command execution looks like: %s" % (command))
        FNULL = open(os.devnull, 'w')
        process = subprocess.Popen(command, shell=True, stdout=FNULL, stderr=subprocess.STDOUT)
        process.wait()
        FNULL.close()
        # if return code of mongodump execution not 0 raise an exception
        if process.returncode != 0:
            self.logger.warn("mongodump execution return code: %s" % (str(process.returncode)))
            raise Exception('mongodump return code is not 0')
        self.logger.debug("mongodump execution successful")

        return True

    def verify(self):
        ''' verify a backup is usable '''
        tar = tarfile.open(self.file_path + self.file_name + ".tar.gz", "r:gz")
        members = tar.getnames()
        # self.logger.debug(members)
        members = (self.file_path + s for s in members)
        # m_cnt = len(members)
        # self.logger.debug('archive count: %s' % (str(m_cnt)))
        # fs_cnt  = sum([len(files) for r, d, files in os.walk(self.file_path + self.file_name)])
        # self.logger.debug('file system count: %s' % (str(fs_cnt)))
        # if fs_cnt != m_cnt:
        #    raise Exception('archive file count does not match filesystem file count')

        for path, dirs, files in os.walk(os.path.abspath((self.file_path + self.file_name))):
            for filename in files:
                abs_fn = path + "/" + filename
                if abs_fn not in members:
                    raise Exception('%s not found in archive' % (abs_fn))
        tar.close()
        self.logger.info("verified compressed archive successfully")
        return True

    def cleanup(self):
        ''' cleanup old backup data '''
        # remove backups directory
        shutil.rmtree(self.file_path + self.file_name)

        # remove old backups based on last modified time
        for f in os.listdir(self.file_path):
            self.logger.debug("checking %s.." % (str(f)))
            mtime = os.stat(os.path.join(self.file_path, f)).st_mtime
            # default retention policy
            if self.interval < 1 :
                # if within 24 hours
                if mtime > self.now - 86400:
                    pass
                # if first hour, for 7 days
                elif mtime > self.now - 7 * 86400 and time.gmtime(mtime).tm_hour == 0:
                    pass
                # if monday, for 1 month
                elif mtime > self.now - 31 * 86400 and time.gmtime(mtime).tm_hour == 0 and time.gmtime(mtime).tm_wday == 0:
                    pass
                # Day 1 of the month, for 1 year
                elif mtime > self.now - 366 * 86400 and time.gmtime(mtime).tm_hour == 0 and time.gmtime(mtime).tm_mday == 1:
                    pass
                else:
                    if os.path.isfile(self.file_path + f):
                        self.logger.info("removing file: %s", str(f))
                        try:
                            os.remove(os.path.join(self.file_path, f))
                        except Exception as err:
                            self.logger.error(err)
                    else:
                        shutil.rmtree(os.path.join(self.file_path, f))
            # keep backups based on days (old method)
            else:
                if mtime < self.now - self.interval * 86400:
                    if os.path.isfile(self.file_path + f):
                        self.logger.info("removing file: %s", str(f))
                        try:
                            os.remove(os.path.join(self.file_path, f))
                        except Exception as err:
                            self.logger.error(err)
                    else:
                        shutil.rmtree(os.path.join(self.file_path, f))
        return True


def main():
    ''' main loop '''
    parser = argparse.ArgumentParser(description='mongo_backup script')
    parser.add_argument(
        'interval',
        type=str,
        default=-1,
        nargs='?',
        help='how many days of backups to keep')
    parser.add_argument(
        '-v', '--verify', action="store_true",
        help='just verify archive is ok')
    args = parser.parse_args()
    logger.debug("parsed arguments successfully")
    backup = BackupMongo(args.interval)

    # if verify flag is set.
    if (args.verify):
        logger.debug("verify flag set!")
        try:
            backup.verify()
            logger.debug("ran backup.verify()")
        except Exception as err:
            logger.error("exeception in backup.verify(): %s" % err)
            sys.exit(1)
        logger.debug("exiting early on verify flag True.")
        sys.exit(0)

    # attempt to export mongo collections
    try:
        backup.export()
    except Exception as err:
        logger.error("exeception in backup.export(): %s" % err)
        sys.exit(2)
    # attempt to compress exported collections
    try:
        backup.compress()
    except Exception as err:
        logger.error("exeception in backup.compress(): %s" % err)
        sys.exit(2)
    # attempt to verify compressed archive
    try:
        backup.verify()
    except Exception as err:
        logger.error("exeception in backup.verify(): %s" % err)
        sys.exit(2)
    # attempt to cleanup old backups
    try:
        backup.cleanup()
    except Exception as err:
        logger.error("exeception in backup.cleanup(): %s" % err)
        sys.exit(2)

    logger.debug("reached end of execution main loop, exiting.")
    sys.exit(0)


if __name__ == "__main__":
    main()
