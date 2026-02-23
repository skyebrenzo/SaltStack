{% 
  from 'perfdashboard/files/vars.jinja' import
    perfdash_tarball,
    perfdash_repo,
    perfdash_version,
    destination_file,
    perfuser,
    perfdash_dir,
    dashboard_subdir,
    perfdashboard_current_link,
    with context 
%}

downloaded:
  cmd.run:
    - name: 'curl -L https://cip.user:%24599nLL%25%40hGb@repo.symphony.com/artifactory/{{ perfdash_repo }}/com/symphony/performance/{{ perfdash_version }}/{{ perfdash_tarball }} -o {{ destination_file }}'
    - creates: {{ destination_file }}

managed:
  cmd.run:
    - name: |
        chown {{ perfuser }}:{{ perfuser }} {{ destination_file }}
        mkdir -vp {{ perfdash_dir }}
        tar xvzf {{ destination_file }} -C {{ perfdash_dir }}
        ln -snf {{ dashboard_subdir }} {{ perfdashboard_current_link }}
        chown -R {{ perfuser }}:{{ perfuser }} {{ perfdashboard_current_link }}
        chown -R {{ perfuser }}:{{ perfuser }} {{ perfdash_dir }}
        chown {{ perfuser }}:{{ perfuser }} {{ perfdashboard_current_link }}
        chmod 710 /home/{{ perfuser }}/
        usermod -a -G {{ perfuser }} nginx
