#!/usr/bin/env bash
service=sssd

if (( $(ps -ef | grep -v grep | grep $service | wc -l) > 0 ))
then
		echo "Foxpass $service is running!!!"
		exit 0
else
		echo "Foxpass $service is not running!!!"
		exit 1
fi
