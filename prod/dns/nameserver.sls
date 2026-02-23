{% from 'common/env_vars.sls' import ec2_region,env,stype,os,hostname,domain with context %}

{% set pod = salt['grains.get']('pod', '') %}
{% set boto_profile = 'infra-tools-' + pod %}

#-------------------------------------------------------------------------------
# packages
#-------------------------------------------------------------------------------
nameserver_dnsmasq:
  pkg:
    - name: dnsmasq
    - installed
  service:
    - name: dnsmasq
    - enabled

nameserver_python_pip:
  pkg:
    - name: python-pip
    - installed

#-------------------------------------------------------------------------------
# setup header / footer files
#-------------------------------------------------------------------------------
nameserver_hosts_header:
  file.managed:
    - name: /etc/hosts.header
    - contents: #
    - user: root
    - group: root
    - mode: 644

nameserver_hosts_header_prepend:
  file.prepend:
    - name: /etc/hosts.header
    - text: |
        #---------- /etc/hosts.header - begin ----------
        127.0.0.1   localhost localhost.localdomain localhost4 localhost4.localdomain4
        ::1         localhost localhost.localdomain localhost6 localhost6.localdomain6

nameserver_hosts_header_append:
  file.append:
    - name: /etc/hosts.header
    - text: |
        #---------- /etc/hosts.header - end ----------

nameserver_hosts_footer:
  file.managed:
    - name: /etc/hosts.footer
    - contents: #
    - user: root
    - group: root
    - mode: 644

nameserver_hosts_footer_prepend:
  file.prepend:
    - name: /etc/hosts.footer
    - text: |
        #---------- /etc/hosts.footer - begin ----------

nameserver_hosts_footer_append:
  file.append:
    - name: /etc/hosts.footer
    - text: |
        #---------- /etc/hosts.footer - end ----------

#-------------------------------------------------------------------------------
# setup dnsmasq
#-------------------------------------------------------------------------------
nameserver_dnsmasq_conf:
  file.managed:
    - name: /etc/dnsmasq.conf
    - source: salt://dns/dnsmasq.conf
    - user: root
    - group: root
    - mode: 644

#-------------------------------------------------------------------------------
# resolv.conf for dns server
#-------------------------------------------------------------------------------
nameserver_resolv_conf:
  file.managed:
    - name: /etc/resolv.conf
    - user: centos
    - group: centos
    - mode: 644
    - contents: |
        search symphony.com
        nameserver 127.0.0.1
        nameserver 8.8.8.8

#-------------------------------------------------------------------------------
# setup dns sync tools
#-------------------------------------------------------------------------------
nameserver_tools_bin:
  file.recurse:
    - name: /srv/bin
    - source: salt://bin
    - user: root
    - group: root
    - dir_mode: 755
    - file_mode: 755
    - include_pat: syncNameServer*.py
    - makedirs: True

nameserver_tools_lib:
  file.recurse:
    - name: /srv/lib/devops
    - source: salt://lib/devops
    - user: root
    - group: root
    - dir_mode: 755
    - file_mode: 644
    - makedirs: True

nameserver_creds:
  file.managed:
    - name: /root/.boto
    - user: root
    - group: root
    - mode: 600
    - contents: |
        [Credentials]
        aws_access_key_id = {{ pillar[boto_profile]['keyid'] }}
        aws_secret_access_key = {{ pillar[boto_profile]['key'] }}

nameserver_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed entries -DO-NOT-EDIT-"
    - content: |
         #
         */5 * * * * root export BOTO_CONFIG=/root/.boto; /bin/python /srv/bin/syncNameServer.py --region "{{ ec2_region }}" --pod {{ pod }} --ipstype private --outfile "/etc/hosts" > /tmp/sync_dns.out 2>&1; kill -HUP `cat /var/run/dnsmasq.pid`
         #
    - marker_end: "# END managed entries --"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

nameserver_enable:
  cmd.run:
    - name: systemctl enable dnsmasq

nameserver_start:
  cmd.run:
    - name: systemctl restart dnsmasq

