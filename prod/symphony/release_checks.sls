{% from 'common/env_vars.sls' import hostname %}

{% set env = 'prod' %}
{% set today = None | strftime("%a") | lower %}
{% set force_release = salt['pillar.get']('force_release', False) %}

release_checks_today:
  cmd.run:
    - name: echo "Today is:"" {{ today }}"

{% if env == 'prod' %} #{

{% if force_release == True %} #{

release_checks_force_release:
  cmd.run:
    - name: echo "Release Checks:"" FORCE"

{% elif today is defined and
        today != 'mon' and
        today != 'tue' and
        today != 'wed' and
        today != 'thu' and
        today != 'fri' %}

release_checks_mid_week_prod_check:
  cmd.run:
    - name: echo "Release Day Check:"" PASS"

{% else %}

release_checks_mid_week_prod_abort1:
  cmd.run:
    - name: echo "Release Day Check:"" ABORT"

release_checks_mid_week_prod_abort2:
  cmd.run:
    - name: echo "Attempting to release to PROD during weekday:"" {{ today }}"

release_checks_mid_week_prod_abort3:
  cmd.run:
    - name: echo "To Override Set:"" pillar='{\"force_release\":"" True}' on command line"

release_checks_mid_week_prod_abort10:
  cmd.run:
    - name: echo "Aborting Release..." && exit 1
    - failhard: True

{% endif %} #} if force_release

{% else %}
release_checks_non_prod:
  cmd.run:
    - name: echo "Release Checks:"" PASS:"" NON-PROD"

{% endif %} #} if env
