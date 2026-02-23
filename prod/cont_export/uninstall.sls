cont_export_uninstall_symphony-shared-ceservice:
  pkg.purged:
    - name: symphony-shared-ceservice

cont_export_uninstall_file_absent_tomcat_webapps_ceservice_war:
  file.absent:
    - name: /opt/tomcat/webapps/ceservice.war

cont_export_uninstall_file_absent_tomcat_webapps_ceservice_dir:
  file.absent:
    - name: /opt/tomcat/webapps/ceservice
