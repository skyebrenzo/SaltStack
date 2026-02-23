{% set supported_versions = ["2019.2.5", "2019.2.8", "2018.3.2"] %}
{% if grains.saltversion in supported_versions %}
{% set saltpatch = salt['grains.get']('saltversion') %}

{% set saltpath = "/usr/lib/python2.7/site-packages" %}

# Just in case there is no patch command installed
patch:
  pkg.installed

# We use directory name here (saltpath) to apply patches that touch multiple files
periodic_callback_patch:
  file.patch:
    - name: '{{ saltpath }}'
    - source: salt://salt_master/files/patches/{{saltpatch}}-part1.patch
    - strip: 1
    - reject_file: "/tmp/salt-patch-reject"
    - require:
        - pkg: patch

periodic_callback_patch2:
  file.patch:
    - name: '{{ saltpath }}'
    - source: salt://salt_master/files/patches/{{saltpatch}}-part2.patch
    - strip: 1
    - reject_file: "/tmp/salt-patch2-reject"
    - require:
        - pkg: patch

# Set the ping_interval option after the patch is applied
set_ping_interval:
  file.managed:
    - name: '{{ salt["file.join"](salt["config.get"]("config_dir"), "minion.d", "ping_interval.conf") }}'
    - contents: |
        ping_interval: 15
    - onchanges:
        - periodic_callback_patch

restart_salt_minion:
  cmd.run:
    - name: |
        echo '/usr/bin/salt-call --local service.restart salt-minion' | at now + 2 minute
        echo '/usr/bin/salt-call --local service.restart salt-master' | at now + 1 minute
    - bg: true
    - onchanges:
      - file: set_ping_interval
{%- else %}

salt_mismatch_version_skip:
  cmd.run:
    - name: echo "skipping:"" instance salt version is unsupported for patching - update salt_master first to a supported version {{ supported_versions }}"

{%- endif %}
