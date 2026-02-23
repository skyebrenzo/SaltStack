dependencies_sync_modules:
  module.run:
    - name: saltutil.sync_modules
    - refresh: True

python_get_pip_main:
  module.run:
    - name: python_get_pip9.main

dependencies_refresh_modules:
  module.run:
    - name: saltutil.refresh_modules
    - async: false

pip_upgrade:
  pip.installed:
    - name:    # version 10.0.1 is required for Salt 2018.3.5
    - ignore_installed: True

pip_install_cffi:
  pip.installed:
    - name: cffi==1.13.1
    - ignore_installed: True

pip_install_requests:
  pip.installed:
    - name: requests==2.23
    - ignore_installed: True

pip_install_certifi:
  pip.installed:
    - name: certifi

pip_install_cryptography:
  pip.installed:
    - name: cryptography==2.8

pip_install_pydns:
  pip.installed:
    - name: dnspython

pip_install_six:
  pip.installed:
    - name: six>=1.5.2

remove_yum_openssl:
  file.absent:
    - name: /usr/lib64/python2.7/site-packages/OpenSSL

pip_install_pyopenssl:
  pip.installed:
    - name: pyOpenSSL==19.1.0
    - no_deps: True
    - ignore_installed: True

pip_install_pyasn1:
  pip.installed:
    - name: pyasn1==0.4.8

pip_install_pyasn1_modules:
  pip.installed:
    - name: pyasn1_modules==0.2.8

pip_install_javaobj:
  pip.installed:
    - name: javaobj-py3

pip_install_pycryptodomex:
  pip.installed:
    - name: pycryptodomex>=3.9.7

pip_install_pyjks:
  pip.installed:
    - name: pyjks==20.0.0
    - no_deps: True
