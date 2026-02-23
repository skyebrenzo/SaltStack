{#
 # Description:
 #   - this state loads the consul-template templates into consul
-#}

consul_template_load_start:
  cmd.run:
    - name: echo "starting..."

include:
  - consul.consul-template.templates.tomcat
  - consul.consul-template.templates.nginx

consul_template_load_stop:
  cmd.run:
    - name: echo "stopping..."

