saltenv-test:
  cmd.run:
    - name: |
        echo "DEBUG saltenv={{ saltenv }} sls=local.common.test"
