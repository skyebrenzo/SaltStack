#Filebeat

Deploy
salt ${minion} 'state.sls elk.filebeat'

Dependencies

# Pillar value
```
filebeat:
  collector_cluster: ['endpoint.symphony.com', 'endpoint2.symphony.com']
  inputs:
    nginx: [proxy-access, proxy-error]
    tomcat: [livecurrent, catalina]
  inputs_json:
    {index_type}: [logfile_name, logfile_name]
  inputs_gz:
    {index_type}: [FULLPATH_logfile_name, FULLPATH_logfile_name]
```
