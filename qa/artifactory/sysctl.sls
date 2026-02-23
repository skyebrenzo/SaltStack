{% from 'artifactory/files/vars.jinja' import fqdn,domain with context %}

/etc/sysctl.conf:
  file.append:
    - text:
      - kernel.hostname={{ fqdn }}
      - kernel.domainname={{ domain }} 
