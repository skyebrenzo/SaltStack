{% from 'common/env_vars.sls' import env,user,group %}

docs_pillar_gen_flags:
  cmd.run:
    - name: ./gen_flags.sh /srv/pillar/{{ env }}/pods /srv/salt/prod/docs/pillar
    - cwd: /srv/salt/prod/docs/pillar

docs_pillar_gen_docs:
  cmd.run:
    - name: ./gen_flags_docs.py -i /srv/salt/prod/docs/pillar -o /srv/salt/prod/docs/pillar
    - cwd: /srv/salt/prod/docs/pillar

