{% set solr_boot = salt['grains.get']('solr_boot', False) %}
{% set solr_cores = ["socialmessage","people_alias","room"] %}
include:
  - solr.stop
  - solr.uninstall
  - solr.remove_node
  - solr.create_node
  - solr.init
{% if solr_boot == True %}
  -  solr.collections_creation

{% for solr_core in solr_cores %}
solr_{{solr_core}}_validate_cores:
  http.query:
    - name:  "http://localhost:8883/solr/admin/cores?action=reload&core=${solr_core}"
    - status: 200

solr_{{solr_core}}_validation_failure:
  cmd.run: 
    - name: echo -e "cores failed to be installed, re-run collections_creation"
    - onfail:
        - http: solr_{{solr_core}}_validate_cores
{% endfor %}
{% endif %}
