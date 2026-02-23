actions:
  - action: close
    description: >-
      Close indices after 14 days to save Ram
    options:
      ignore_empty_list: True
      continue_if_exception: False
      disable_action: False
    filters:
      - filtertype: age
        source: creation_date
        direction: older
        unit: days
        unit_count: 7
      - filtertype: kibana
        exclude: True
  - action: delete_indices
    description: >-
      Delete indices older than 45 days (based on index name).
      Ignore the error if the filter does not result in an actionable
      list of indices (ignore_empty_list) and exit cleanly.
    options:
      ignore_empty_list: True
      continue_if_exception: False
      disable_action: False
    filters:
      - filtertype: pattern
        kind: prefix
        value: symphony-client
      - filtertype: age
        source: creation_date
        direction: older
        unit: weeks
        unit_count: 2
  - action: delete_indices
    description: >-
      Delete indices older than 45 days (based on index name).
      Ignore the error if the filter does not result in an actionable
      list of indices (ignore_empty_list) and exit cleanly.
    options:
      ignore_empty_list: True
      continue_if_exception: False
      disable_action: False
    filters:
      - filtertype: pattern
        kind: suffix
        value: '.*$'
      - filtertype: age
        source: creation_date
        direction: older
        unit: days
        unit_count: 31
      - filtertype: kibana
        exclude: True
