splunk_run_cmd:
  local.state.apply:
    # target salt master
    - tgt: {{ grains['host'] }}
    - arg:
      - splunk.universal-forwarder._update_kv_return
    - kwarg:
        saltenv: {{ salt['grains.get']('env') }}
        concurrent: True
        pillar:
          hostname: {{ data["data"]["host"] }}
          data: {{ data["data"] | json }}
