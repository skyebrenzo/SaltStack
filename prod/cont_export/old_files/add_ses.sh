#!/bin/sh

cat >> /data/elasticsearch/config/elasticsearch.yml << EOF

watcher.actions.email.service.account:
     ses_account:
         email_defaults:
             from: michael.milan@symphony.com
         smtp:
             auth: true
             starttls.enable: true
             starttls.required: true
             host: email-smtp.us-east-1.amazonaws.com
             port: 587
             user: "AKIAI555UUP6XCWPLEWA"
             password: "AjaH8wxUIT67DhCHPtCE6o9EL3NHH+TDv6ptFZoU6vcF"

EOF

