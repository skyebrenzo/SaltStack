set_user_prompt:
  file.managed:
    - name: /etc/profile.d/sym_user_prompt.sh
    - source: salt://ssh/files/sym_user_prompt.sh.jinja
    - template: jinja
    - replace: True
    - user: root
    - group: root
    - mode: 644
