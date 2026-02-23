#! /usr/bin/env python

from elasticsearch import Elasticsearch
import datetime
import socket
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

hostname = socket.gethostname()
es = Elasticsearch(hostname, port=9200)
today = datetime.date.today()

#query elasticseach for class, loglevel and timestamp key/values

classesSearch = [
    "com.symphony.retention.RetentionService",
    "com.gs.ti.wpt.lc.logging.service.AuditTrailLoggingServiceImpl",
    "com.symphony.cecserviceweb.context.AppContext"
]

def findMatch():

    for i in range(len(classesSearch)):

        res = es.search(
            index='tomcat',
            body={
                "query": {
                    "bool": {
                        "must": [
                            {
                                "match": {
                                    "class": classesSearch[i]
                                }
                            },
                            {
                                "match": {
                                    "loglevel": "ERROR"
                                }
                            },
                            {
                                "range": {
                                    "@timestamp": {
                                        "gte": "now-3h",
                                        "lte": "now"
                                    }
                                }
                            }
                        ]
                    }
                }
            }
        )
        if res['hits']['hits'] != []:
            for hit in res['hits']['hits']:
                var = ("Host: %(host)s\nLog Level: %(loglevel)s\nMessage: %(message)s" % hit["_source"])
                email(var)


#email function called if result is generated

def email(message):
    user = "AKIAJKKI4E5E2NC7MPTA"
    pw = "Aozk0aETKA76e88CqpoAjbtA+J3ak4+iEZb3rp193PoA"
    timeout = 10
    host = 'email-smtp.us-east-1.amazonaws.com'
    port = 587

    FROM = 'no-reply-qa@symphony.com'
    TO = 'qa_alert@symphony.com'

    msg = MIMEMultipart('alternative')
    msg['From'] = 'no-reply-qa@symphony.com'
    msg['To'] = 'qa_alert@symphony.com'
    msg['Subject'] = "Content Export Error from: %s on %s" % (hostname, today)
    body = MIMEText(message)
    msg.attach(body)

    server = smtplib.SMTP(host, port, timeout)
    server.set_debuglevel(1)
    server.starttls()
    server.login(user, pw)
    server.sendmail(FROM, TO, msg.as_string())
    server.quit()

def main():
    findMatch()

if __name__ == "__main__":
    main()
