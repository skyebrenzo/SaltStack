stop_postfix:
  service.dead:
    - name: postfix
    - enable: false
