#!/bin/sh
python /opt/sensu/util/sensu_subscribe.py --path /etc/sensu/conf.d/client.json --subscription after_symphony_upgrade --action unsubscribe
