# need this gem for latency check
# fpm -s gem -t rpm -x "*build_info" -x "*doc" --iteration 29
# use iteration number to match sensu release
{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}

rubygem-net_ping_package:
  pkg.installed:
    - refresh: True
    - require:
      - pkg: sensu-package
    - fromrepo: symphony_services
    - pkgs:
      - symphony-es-net-ping: 0:2.0.1-29
      - symphony-es-sys-filesystem: 0:1.1.7-29
      - symphony-es-mime-types: 0:3.1.0-29
      - symphony-es-rest-client: 0:2.0.2-29
      - symphony-es-http-cookie: 0:1.0.3-29
      - symphony-es-domain_name: 0:0.5.20170404-29
      - symphony-es-unf: 0:0.1.4-29
      - symphony-es-unf_ext: 0:0.0.7.4-29
      - symphony-es-mime-types-data: 0:3.2016.0521-29
      - symphony-es-netrc: 0:0.11.0-29
      - symphony-es-mail: 0:2.6.6-29
      - symphony-es-erubis: 0:2.7.0-29
      - symphony-es-ruby-ntlm: 0.0.4-29
      - symphony-es-sys-proctable: 0:1.1.5-29
      - symphony-es-vmstat: 0:2.3.0-29

# had issues with perms so make sure they are enforced
/opt/sensu/embedded/lib:
  file.directory:
  - dir_mode: 755
  - file_mode: 644
  - recurse:
    - mode
{% endif %}
