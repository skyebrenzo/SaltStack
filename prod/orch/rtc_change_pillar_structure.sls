{#
  Migrate RTC screenshare settings to a different structure to be consumed by CS service.

  Example: salt-run state.orch orch.rtc_change_pillar_structure saltenv=dev

  This script will iterate over all .sls files in the environment's pillar folder and move some
  pillar values as described below. In the case of webrtc_screen_sharing_sources, it is also
  converted from a string list to a comma-separated string.

  <pod>/webrtc_screen_sharing_sources is moved to <pod>/rtc/cs/screenshareSources
  <pod>/webrtc_screen_sharing_chrome_extensionid is moved to <pod>/rtc/cs/chromeExtensionId
  <pod>/webrtc_screen_sharing_chrome_extension_version is moved to <pod>/rtc/cs/chromeExtensionMinVersion

  Important notes:
  - Unordered pillar keys may be ordered when the file is loaded and rewritten.
  - Comments may be removed when the file is loaded and rewritten. If they are needed, they should be added manually.
  - Moved values are set to null after the execution. The serializer is not capable of removing them.
  - If you encounter issues while executing this script, re-execute with debug logging and check the last YAML file that
    it attempted to load. The file may contain duplicate keys or invalid syntax.
#}

{% set pillar_dir = '/srv/pillar/' + saltenv + '/pods' %}
{% set pillar_files = salt['file.find'](pillar_dir, type='f', name='*.sls') %}

{% for pillar_file in pillar_files %}

  {% import_yaml pillar_file as pillar_values %}
  {% if pillar_values %}
    {% set pod_name = pillar_values|first %}
    {% set screen_sources = pillar_values[pod_name].get('webrtc_screen_sharing_sources') %}
    {% set extension_id = pillar_values[pod_name].get('webrtc_screen_sharing_chrome_extensionid') %}
    {% set extension_version = pillar_values[pod_name].get('webrtc_screen_sharing_chrome_extension_version') %}

    {% if screen_sources or extension_id or extension_version %}
    updating_{{pillar_file}}:
      file.serialize:
        - name: {{ pillar_file }}
        - formatter: yaml
        - merge_if_exists: True
        - create: False
        - serializer_opts:
          - default_flow_style: False
          - indent: 2
        - dataset:
            {{ pod_name }}:

              {% if screen_sources %}
              webrtc_screen_sharing_sources:
              {% endif %}

              {% if extension_id %}
              webrtc_screen_sharing_chrome_extensionid:
              {% endif %}

              {% if extension_version %}
              webrtc_screen_sharing_chrome_extension_version:
              {% endif %}

              rtc:
                cs:
                  {% if screen_sources %}
                  screenshareSources: '{{ screen_sources|join(',') }}'
                  {% endif %}

                  {% if extension_id %}
                  chromeExtensionId: '{{ extension_id }}'
                  {% endif %}

                  {% if extension_version %}
                  chromeExtensionMinVersion: '{{ extension_version }}'
                  {% endif %}

    {% endif %}

  {% endif %}

{% endfor %}
