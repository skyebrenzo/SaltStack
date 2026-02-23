
consul_group:
  group.present:
    - name: consul

consul_user:
  user.present:
    - name: consul
    - password: aLxQBD7BnESh3pj
    - groups:
      - consul

