{%
  from 'esd/deploy_run/files/vars.jinja' import
    dashboard_app_version,
    dashboard_app_build
    with context
%}

esd-pillars-validated:

{% if dashboard_app_version is not defined or dashboard_app_version == '' or dashboard_app_build is not defined or dashboard_app_build == '' %}
  cmd.run:
    - name: |
        echo "Unable to get required values from pillars: dashboard_app_version, dashboard_app_build."
        exit 1

{% else %}

  cmd.run:
    - name: echo "Found all required values from pillars."

{% endif %}
