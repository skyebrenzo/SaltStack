{#
 # Description
 #   - this state downloads and applies a JCE patch to support large key sizes
-#}
{% from 'common/env_vars.sls' import user,group,repo_base_url %}
{% from 'devtools/java/java7/vers.sls' import java_home %}

{#-------------------------------------------------------------------------------
 # install java security
 #-------------------------------------------------------------------------------
-#}
java_images_dir:
  file.directory:
    - name: /data/images
    - user: {{ user }}
    - group: {{ user }}
    - mode: 755

java_security_downlaod:
  cmd.run:
    - name: cd /data/images; wget --no-check-certificate '{{ repo_base_url }}/artifactory/services/jce_policy-7/jce_policy-7/jce_policy-7/jce_policy-7-jce_policy-7.zip'
    - runas: {{ user }}
    - unless: test -e /data/images/jce_policy-7-jce_policy-7.zip

java_security_patch_unzip:
  cmd.run:
    - name: cd /data/images; unzip -o jce_policy-7-jce_policy-7.zip
    - runas: {{ user }}

java_security_patch_cp:
  cmd.run:
    - name: cd /data/images/UnlimitedJCEPolicy; cp *.jar {{ java_home }}/jre/lib/security/

