#
# This is the Performance Dashboard Deploy State
#
# Usage:
# salt '<target_minion_name>' state.apply perfdashboard saltenv=dev pillar='{"perfdash_tarball":"<TARBALL_NAME>"}'
#
# params:
# - TARBALL_NAME: name of the Performance Dashboard tarball in Artifactory, WITHOUT the repo URL: https://repo.symphony.com/artifactory/es-tools-local
#   Ex. for this artifact: https://repo.symphony.com/artifactory/es-tools-local/perf-dashboard_2016Jan26_1110.tar.gz the
#   TARBALL_NAME is: perf-dashboard_2016Jan26_1110.tar.gz
#
# Add your name to authors if you do significant work here
# or you just want to be a point of contact / SME.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#   Renato Sousa < rsousa@daitangroup.com >
#

# Include SLS assets
include:

  # dedicated user
  - perfdashboard.perfuser

  # nginx
  - perfdashboard.nginx

  # mysql libs
  - perfdashboard.libmysql

  # virtualenv
  - perfdashboard.virtualenv

  # deploy
  - perfdashboard.deploy

  # stop server
  - perfdashboard.stopserver

  # migrate database
  - perfdashboard.migratedb

  # start server
  - perfdashboard.startserver
