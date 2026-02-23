{% if (grains['env'] == 'prod' or grains['env'] == 'uat' or grains['env'] == 'qa') %}

elasticsearch:
  pip.installed

sendgrid:
  pip.installed

{% endif %}

