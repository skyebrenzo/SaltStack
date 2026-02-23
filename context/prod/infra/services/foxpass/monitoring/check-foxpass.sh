#!/bin/sh

## api call to foxpass to retrieve the public key.
## add secret (foxpass_api_key pillar)

user="foxpass.monitoring"
secret=""
hostname=`hostname`
aws_instance_id=`curl -s -q -f http://169.254.169.254/latest/meta-data/instance-id`
aws_region_id=`curl -s -q -f http://169.254.169.254/latest/meta-data/placement/availability-zone | sed 's/.$//'`
data=`curl -s -q -m 5 -f -H "Authorization: Token ${secret}" "https://foxpass.symphony.com/api/sshkeys/?user=${user}&hostname=${hostname}&aws_instance_id=${aws_instance_id}&aws_region_id=${aws_region_id}" 2>/dev/null`

if [ -z "$data" ];
then
    echo "api call failed & returned an empty string"
    exit 1
else
    echo "api call returned successfully"
    exit 0
fi

exit $?
