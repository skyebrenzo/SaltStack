#!/usr/bin/env python
import gzip
import io
import os
import socket
import sys
import signal


def set_exit_handler(func):
    signal.signal(signal.SIGTERM, func)
def on_exit(sig, func=None):
    print "exit handler triggered"
    sys.exit(1)


def processFiles(args):
    input_filemask = "gz"
    directory = args[1]
    if os.path.isdir(directory):
        print "processing a directory, WARNING this may timeout your state run"
        list_of_files = glob.glob('%s/*.%s' % (directory, input_filemask))
    else:
        print "processing a list of files"
        list_of_files = sys.argv[1:]

    for file_name in list_of_files:
        print file_name
        send_logs(file_name)


def send_logs(file):
    sock = socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
    try:
        gz = gzip.open(file, 'rb')
        f = io.BufferedReader(gz)
    except:
        print('ERROR: no log file found for', file, 'verify path and rerun')
        pass
    for line in f:
        try:
            sock.sendto(line, ("localhost", 12111))
        except IOError as errmsg:
            print('socket', socket, ' sending error: ', errmsg)
            return Exceptions['SOCKET_ERROR']
    f.close()

if __name__ == '__main__':
    if (len(sys.argv) > 1):
        processFiles(sys.argv)
    else:
        print 'list of files needed as sysargs'
    set_exit_handler(on_exit)
