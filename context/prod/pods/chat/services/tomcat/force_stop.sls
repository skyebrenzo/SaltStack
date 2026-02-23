
pods_chat_services_tomcat_force_stop:
  cmd.run:
    - name: pkill -u tomcat > /dev/null 2>&1; echo

chat_services_tomcat_force_kill:
  cmd.run:
    - name: pkill -9 -u tomcat > /dev/null 2>&1; echo

