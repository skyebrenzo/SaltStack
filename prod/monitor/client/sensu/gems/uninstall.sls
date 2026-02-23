{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
rubygem-sys_filesystem_uninstall:
  pkg.removed:
    - fromrepo: symphony_services
    - pkgs:
      - rubygem-sys-filesystem 0:1.1.7-29
      - rubygem-net-ping: 0:2.0.1-29
      - rubygem-mime-types-data: 0:3.2016.0521-29
      - rubygem-mime-types: 0:3.1.0-29
      - rubygem-netrc: 0:0.11.0-29
      - rubygem-unf_ext: 0:0.0.7.4-29
      - rubygem-unf: 0:0.1.4-29
      - rubygem-domain_name: 0:0.5.20170404-29
      - rubygem-http-cookie: 0:1.0.3-29
      - rubygem-rest-client: 0:2.0.2-29
      - rubygem-mail: 0:2.6.6-29
      - rubygem-erubis: 0:2.7.0-29
      - rubygem-ruby-ntlm: 0.0.4-29
      - rubygem-sys-proctable: 0:1.1.5-29
      - rubygem-vmstat: 0:2.3.0-29
      - symphony-es-net-ping
      - symphony-es-sys-filesystem
      - symphony-es-mime-types
      - symphony-es-rest-client
      - symphony-es-http-cookie
      - symphony-es-domain_name
      - symphony-es-unf
      - symphony-es-unf_ext
      - symphony-es-mime-types-data
      - symphony-es-netrc
      - symphony-es-mail
      - symphony-es-erubis
      - symphony-es-ruby-ntlm
      - symphony-es-sys-proctable
      - symphony-es-vmstat
{% endif %}
