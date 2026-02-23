
nss_install:
  pkg.installed:
     - name: nss

/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem:
  file:
    - managed
    - source: salt://_a_binaries/certs/cabundle-ES-1831/tls-ca-bundle.pem
    - user: root
    - group: root
    - mode: 111
