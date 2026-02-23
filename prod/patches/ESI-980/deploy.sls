xpod_message_search_tools:
  file.recurse:
    - name: /data/xpod/tools/
    - source: salt://patches/ESI-980/files/
    - include_empty: True
    - user: xpod 
    - group: xpod 
    - dir_mode: 750
    - file_mode: 755
