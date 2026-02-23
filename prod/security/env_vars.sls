
# Set of common variables for the security module

# SFTP for key-audit state

{% if saltenv == 'uat' %}
  {% set sftp_url = 'fileupload.symphony.com/upload_uat/' -%}
{% elif saltenv == 'dev' %}
  {% set sftp_url = 'fileupload.symphony.com/upload_dev/' -%}
{% elif saltenv == 'qa' %}
  {% set sftp_url = 'fileupload.symphony.com/upload_qa/' -%}
{% else %}
  {% set sftp_url = 'fileupload.symphony.com/upload/' -%}
{% endif %}
