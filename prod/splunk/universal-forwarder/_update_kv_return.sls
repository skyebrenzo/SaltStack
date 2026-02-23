splunk_update_kv:
  cmd.run:
    - name: |
        splunk_kv_url={{ salt['pillar.get']('splunk:api:pod_kv_url') }}
        username={{ salt['pillar.get']('splunk:api:username', 'admin') }}
        password={{ salt['pillar.get']('splunk:api:password', 'pass') }}
        hostname={{ salt['pillar.get']('hostname') }}
        data='{{ salt['pillar.get']('data') | json }}'

        json_all=$(curl -sSk -X GET -u $username:$password $splunk_kv_url?query=%7B%22host%22%3A%22${hostname}%22%7D)
        keys=$(jq '.[]._key' -r <<< "$json_all")
        if [ -z "$keys" ]; then
          echo "creating new key:"
          curl -sSk -X POST -u $username:$password $splunk_kv_url -H 'Content-Type: application/json' -d "$data"
        else
          first=true
          for k in $keys; do
            if [ $first = true ]; then
              json_old=$(jq -S '.[0] | del(._key) | del(._user)' <<< $json_all)
              json_new=$(jq -S '.' <<< $data)
              if [ "$json_old" == "$json_new" ]; then
                echo "no change in data, not updating"
              else
                echo "updating: $k"
                curl -sSk -X POST -u $username:$password $splunk_kv_url/$k -H 'Content-Type: application/json' -d "$data"
                first=false
              fi
            else
              echo "deleting duplicates: $k"
              curl -sSk -X DELETE -u $username:$password $splunk_kv_url/$k
            fi
          done
        fi
