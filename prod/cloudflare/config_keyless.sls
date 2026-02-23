{# This state installs and configures cloudflare keyless servers and copies corresponding certs from pillar #}

{#% set keyless_auth_key =  salt['pillar.get']('keyless_ssl:keyless_auth_key') %#}
{#% set keyless_auth_cert =  salt['pillar.get']('keyless_ssl:keyless_auth_cert') %#}
{#% set symphony_chain_cert =  salt['pillar.get']('keyless_ssl:symphony_chain_cert') %#}
{#% set symphony_public_cert =  salt['pillar.get']('keyless_ssl:symphony_public_cert') %#}
{#% set symphony_private_key =  salt['pillar.get']('keyless_ssl:symphony_private_key') %#}

{% set current_path = salt['environ.get']('PATH', '/bin:/usr/bin') %}
{% set goversion = '1.6' %}
{% set user = 'gokeyless' %}
{% set group = 'gokeyless' %}
{% set service = 'gokeyless' %}

permisssive:
  selinux.mode

{% for pkg in ['wget','git'] %}
{{ pkg }}:
  pkg.installed
{% endfor %}

golang_install:
  cmd.run:
    - name: wget --user services.download --password services.download1911 -nv -O - https://repo.symphony.com/artifactory/es-local-other/go1.6.linux-amd64.tar.gz | tar -C /usr/local/ -xzf -

/usr/local/go:
  file.directory:
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

/etc/profile.d/golang.sh:
  file.managed:
    - source: salt://cloudflare/files/golang.sh
    - user: root
    - group: root
    - mode: 750
    - makedirs: True

run_golang_script:
  cmd.run:
    - name: /etc/profile.d/golang.sh

gokeyless:
  user.present:
    - fullname: {{ user }}
    - home: /usr/local/{{ user }}
    - createhome: True
    - system: True

create_dirs:
  file.directory:
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True
    - names:
      - /data/keyless/auth
      - /data/keyless/web
      - /usr/local/gokeyless

/usr/local/gokeyless/go:
  file.symlink:
    - target: /usr/local/go
    - user: {{ user }}
    - group: {{ group }}

/usr/local/gokeyless/keyless:
  file.symlink:
    - target: /data/keyless

go_get_keyless:
  cmd.run:
    - name: go get -u github.com/cloudflare/gokeyless/...
    - env:
      - PATH: {{ [current_path, '/usr/local/gokeyless/go/bin']|join(':') }}
      - GOPATH: "/usr/local/gokeyless/go"

go_install_keyless:
  cmd.run:
    - name: go install github.com/cloudflare/gokeyless/cmd/gokeyless/...
    - env:
      - PATH: {{ [current_path, '/usr/local/gokeyless/go/bin']|join(':') }}
      - GOPATH: "/usr/local/gokeyless/go"

cloudflare_cert_download:
  cmd.run:
    - name: "wget -nv -O keyless_cacert.pem https://raw.githubusercontent.com/cloudflare/keyless/master/pkg/keyless_cacert.pem"
    - cwd: /data/keyless/auth

/data/keyless/auth/keyless_auth.key:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/keyless_auth.key
    - user: {{ user }}
    - group: {{ group }}

/data/keyless/auth/keyless_auth.pem:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/keyless_auth.pem
    - user: {{ user }}
    - group: {{ group }}

/data/keyless/web/symphony-chain.pem:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/symphony-chain.pem
    - user: {{ user }}
    - group: {{ group }}

/data/keyless/web/symphony-public.pem:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/symphony-public.pem
    - user: {{ user }}
    - group: {{ group }}

/data/keyless/web/symphony-private.pem:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/symphony-private.pem
    - user: {{ user }}
    - group: {{ group }}

/data/keyless/web/symphony-private.key:
  file.managed:
    - source: salt://_a_binaries/certs/cloudflare/symphony-private.key
    - user: {{ user }}
    - group: {{ group }}

/etc/systemd/system/{{ service }}.service:
  file.managed:
    - source: salt://cloudflare/files/{{ service }}.service
    - mode: 660

keyless_ssl_service:
  service.running:
    - name: {{ service }}
    - enable: True
