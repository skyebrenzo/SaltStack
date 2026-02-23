centos_ca_certificates_update:
  pkg.latest:
    - pkgs:
      - ca-certificates
      - p11-kit-trust
      - p11-kit
    - disablerepo: '*'
    - enablerepo:
      - base
      - updates
