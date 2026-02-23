# State to clean up docker containers and images.
#
# Depends on state
# - esd_deploy.dirs_created
# - esd_deploy.templates_processed
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

# Jinja var import
{%
  from 'esd/deploy_run/files/vars.jinja' import
    esd_temp_dir,
    docker_registry,
    docker_repo,
    with context
%}

esd-docker-images-cleaned:
  cmd.run:
    - name: |
        cd {{ esd_temp_dir }}
        docker stop $(docker ps | grep esd_java | awk {'print $1'})
        docker stop $(docker ps | grep esd_nginx | awk {'print $1'})
        docker stop $(docker ps | grep hello-world | awk {'print $1'})
        docker rm $(docker ps -a | grep esd_java | awk {'print $1'})
        docker rm $(docker ps -a | grep esd_nginx | awk {'print $1'})
        docker rm $(docker ps -a | grep hello-world | awk {'print $1'})
        docker rmi $(docker images {{docker_registry}}/{{docker_repo}}/esd_nginx -q)
        docker rmi $(docker images {{docker_registry}}/{{docker_repo}}/esd_java -q)
        docker rmi $(docker images hello-world -q)
        docker images