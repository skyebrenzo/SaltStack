
{% set subject_line = 'Completed: Snapshot and Delta ChatRoom Report' %}
{% set SENDER = 'no-reply' %}
{% set RECEIVER = 'charles.lu@symphony.com' %}
{% set CONTENT = 'succeeded' %}

#- name: echo 'subject:'{{ SUBJECT }}'\nFrom:'{{ sender }}'\nTo:'{{ receiver }}
#- name: echo -e "subject:{{ subject }}\nFrom:{{ sender }}\nTo:{{ receiver }}\n{{ content }}" | /sbin/sendmail -t


postfix:
  pkg.installed: []
  service.running:
    - require:
      - pkg: postfix

send_email_notification:
  cmd.run:
    - name: echo -e "subject:"{{ subject_line }}

postfix_is_dead:
  service.dead:
    - name: postfix
