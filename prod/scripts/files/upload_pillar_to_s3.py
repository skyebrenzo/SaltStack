#!/usr/bin/env python

__author__ = 'marcic'
__version__ = '0.1'

import os
import boto3
import tarfile
import datetime
import hashlib
import base64
import socket
import sys

#boto3.set_stream_logger('')

"""
Create a low-level service client session to S3 service.
Uses latest API version, SSL & verifies certificate by default.
"""
aws_access_key_id = ''
aws_secret_access_key = ''
client = boto3.client('s3',
                      aws_access_key_id=aws_access_key_id ,
                      aws_secret_access_key=aws_secret_access_key,
                      region_name='us-east-1'
                      )


def createLogFile(output_log_file):
    """
    Creates empty log file with code 0 which
    is periodically checked by sensu check
    """
    with open(output_log_file, 'w') as output_log:
        output_log.write('0')


def createBucket(bucket, output_log_file):
    """
    Creates s3 bucket called 'symphony-pillar-data' in infra account.
    If bucket already exists, it will return a 200 response.
    """
    print "Creating the bucket: {0}".format(bucket)
    try:
        response = client.create_bucket(
            ACL='private',
            Bucket=bucket,
        )
        print response
    except Exception as e:
        print e.message
        with open(output_log_file, 'w') as output_log:
            output_log.write('1')
        sys.exit(1)



def createTar(tar_file, pillar_dir, output_log_file, keys_dir):
    """
    Creates /srv/pillar tarball inside /tmp folder.
    e.g. /tmp/aws-prod-pillar-16-05-2017.tar.gz
    """

    try:
        with tarfile.open('/tmp/' + tar_file, "w:gz") as tar:
            for name in [pillar_dir, keys_dir]:
                tar.add(name, recursive=True)
    except Exception as e:
        print e.message
        with open(output_log_file, 'w') as output_log:
            output_log.write('1')
        sys.exit(1)


def calculateCheckum(tar_file_path):
    """
    FUNCTION NOT USED
    Accepts tarball file location as argument.
    Calculcates md5 checksum of the tarball which can then
    be compared to the uploaded file in S3.
    """

    md5checksum = hashlib.md5(tar_file_path).digest()
    file_checksum = base64.b64encode(md5checksum).strip()

    print 'Tarball checksum is: {0} '.format(file_checksum)
    return file_checksum


def checkEnvironment(hostname, output_log_file):
    """
    Function used for naming the file.
    Accepts hostname argument which is used for naming the tarball.
    Checks which salt environment it is (prod, uat, etc) and checks
    if it's a gce or aws cloud provider.

    """
    print 'Checking salt environment & cloud provider'

    try:
        environments = ['dev', 'qa', 'stage', 'uat', 'prod']

        salt_environment = None
        for env in environments:
            if 'gce' in hostname and env in hostname:
                salt_environment = 'gce-' + env
            elif env in hostname:
                salt_environment = 'aws-' + env

        print salt_environment
        return salt_environment
    except Exception as e:
        print e.message
        with open(output_log_file, 'w') as output_log:
            output_log.write('1')
        sys.exit(1)


def uploadData(tar_file_path, bucket, tar_file, output_log_file):
    """
    Uses client session to upload to s3 service.
    Uses Server-side encryption ensuring object is
    encrypted as it's written to the disk
    using Amazon encryption algorithm.

    """

    print 'Uploading file {0} to S3'.format(tar_file_path)

    try:
        response = client.upload_file(tar_file_path,
                                      bucket,
                                      tar_file,
                                      ExtraArgs={
                                          'ACL': 'private',
                                          'ServerSideEncryption': 'AES256'
                                      })
        print "Response: {0}".format(response)
    except Exception as e:
        print e.message
        with open(output_log_file, 'w') as output_log:
            output_log.write('1')
        sys.exit(1)
    else:
        if response is None:
            print 'Successfully uploaded file'
            with open(output_log_file, 'w') as output_log:
                output_log.write('0')



def removeTar(tar_file, output_log_file):
    """
    Removes newly created tarball from /tmp after upload
    """
    print 'Removing tarball'

    try:
        os.remove('/tmp/' + tar_file)
    except Exception as e:
        print e.message
        with open('/data/sensu/log/upload_pillar_to_s3.log', 'w') as output_log:
            output_log.write('1')
        sys.exit(1)


def main():

    hostname = socket.gethostname()
    date_today = datetime.datetime.now().strftime('%Y-%m-%d')
    output_log_file = '/data/sensu/log/upload_pillar_to_s3.log'
    salt_environment = checkEnvironment(hostname, output_log_file)

    # naming convention e.g. aws-prod-pillar-16-05-2017.tar.gz
    tar_file = salt_environment + '-pillar-' + date_today + '.tar.gz'
    tar_file_path = '/tmp/' + tar_file
    pillar_dir = '/srv/pillar'
    keys_dir = '/etc/salt/keys'
    bucket = 'symphony-pillar-data'

    createLogFile(output_log_file)
    createBucket(bucket, output_log_file)
    createTar(tar_file, pillar_dir,output_log_file, keys_dir)
    uploadData(tar_file_path, bucket, tar_file, output_log_file)
    removeTar(tar_file, output_log_file)


if __name__ == '__main__':
    main()
