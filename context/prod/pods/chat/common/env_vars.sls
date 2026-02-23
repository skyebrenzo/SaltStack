#=============================================================================
# service type
#=============================================================================
{% set stype  = salt['grains.get']('stype', 'base') %}
{% set sroles = salt['grains.get']('sroles', 'base') %}

#------------------------------------------------------------------------------
# set tomcat override for hazecast nodes...hz nodes currently use tomcat
#------------------------------------------------------------------------------
{% if 'hazelcast' in stype and 'tomcat' not in stype %}
    {% set apply_tomcat_state = True %}
{% else %}
    {% set apply_tomcat_state = False %}
{% endif %}
