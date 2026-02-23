{# For mds module #}
{% set service_url = 'mds.devi.symphony.com' %}
{% set service = 'rtc-cs' %}
{% set unknown_service = 'test-service' %}
{% set change_bit = salt['random.get_str'](length=7) %}
{% set rtc_version = '1.0.0-183' %}
{% set existing_rtc_version = '1.55.0-313' %}
{% set pod_name = 'sym-mob1-dev-chat-glb-1' %}
{% set unknown_service_descriptor = ('{ "group": "test%s", "name": "test-service%s", "path": "/test%s", "repository": "test%s", "githubRootUrl": "https://github.com/SymphonyOSF", "publicService": false, "active": false, "mt": false}' % (change_bit,change_bit,change_bit,change_bit)) %}
{% set deployment_descriptor = ('{"tag": "%s", "name": "%s", "targets": ["%s"]}' % (existing_rtc_version,service,pod_name)) %}

{#
  service_list:
      {% set service_list = salt['mds.query'](service_url=service_url, path=('mds/v1/ms/%s' % service), return_bin=True)|json %}
      cmd.run:
        - name: echo '{{ service_list }}'

  service_exist:
      {% set serv_exist = service_list | load_json %}
      cmd.run:
        - name: echo '{{ serv_exist }}'

  unknown_service_list:
      {% set unknown_service_list = salt['mds.query'](service_url=service_url, path=('mds/v1/ms/%s%s' % (unknown_service,change_bit)), return_bin=True)|json %}
      cmd.run:
        - name: echo '{{ unknown_service_list }}'

  unknown_service_exist:
      {% set unknown_serv_exist = unknown_service_list | load_json %}
      cmd.run:
        - name: echo '{{ unknown_serv_exist }}'

{% if '404' in unknown_serv_exist %}
  {% set create_service_result = salt['mds.query'](
    service_url=service_url,
    path='mds/v1/ms',
    method='POST',
    data=unknown_service_descriptor
  )%}

  unknown_service_create:
      cmd.run:
        - name: >-
            echo 'Service {{ unknown_service_descriptor }} created {{ create_service_result }}'

{% endif %}
#}

  check_image:
      {% set image_check = salt['mds.query'](service_url=service_url, path=('mds/v1/ms/%s/images/%s' % (service, rtc_version)), return_bin=True)|json %}
      {% set image_exist = image_check | load_json %}
      cmd.run:
        - name: >-
            echo Image exist {{ image_check }} {{ image_exist }}

{% if '404' in image_exist  %}
  create_image:
      {% set create_image_result = salt['mds.query'](
          service_url=service_url,
          path=('mds/v1/ms/%s/images' % service),
          method='POST',
          data=('{"tag": "%s", "terraformTag": "master"}' % rtc_version),
          return_bin=True
      )%}
      cmd.run:
        - name: >-
            echo Created image {{ create_image_result }}s

  wait_for_image:
      {% set wait_for_image_result = salt['mds.wait_for_successful_query'](
          service_url=service_url,
          path=('mds/v1/ms/%s/images/%s' % (service, rtc_version)),
          method='GET',
          return_bin=True,
          wait_for=10,
          status=200
      )%}
      cmd.run:
        - name: >-
            echo Waited for image to be created {{ wait_for_image_result }}
{% endif %}

{#
  rtc_debug_deployment_descriptor:
      cmd.run:
        - name: >-
            echo {{ deployment_descriptor }}

  rtc_mds_deploy:
      {% set deployment_result = salt['mds.query'](
        path='mds/v1/deployments',
        service_url=service_url,
        method='POST',
        return_bin=True,
        data=deployment_descriptor
        )|load_json %}
      cmd.run:
        - name: >-
            echo Deployment launched {{ deployment_result['deploymentId'] }}
#}
