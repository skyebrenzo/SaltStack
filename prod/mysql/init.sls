#
# This is the MySQL Server Deployment State
# 
# Add your name to authors if you do significant work here
# or you just want to be a point of contact / SME.
#
# Authors:
#   Matt Joyce < matt.joyce@symphony.com >
#

# Include SLS assets
include:

# Order of operations matters here

  # Add repos for yum
  - mysql.repos
  # Deploys MySQL Environment
  - mysql.mysqld
  # Deploys SMTP Environment
  # - mysql.smtp
