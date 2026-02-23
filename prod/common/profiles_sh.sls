{% from 'common/env_vars.sls' import env, cloud_provider %}
{#
 # Description
 #   - this state sets up common shell profiles with environment vars
 #   - the location of these profiles are under: /etc/profile.d
-#}

common_profiles_sh_sym_env:
  file.managed:
    - name: /etc/profile.d/sym_env.sh
    - source: salt://common/files/sym_env.jinja
    - template: jinja
    - mode: 644
    - defaults:
        env: {{ env }}
        cloud_provider: {{ cloud_provider }}

