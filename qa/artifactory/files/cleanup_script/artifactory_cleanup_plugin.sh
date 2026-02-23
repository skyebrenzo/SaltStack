#!/bin/sh

curl -X POST -v -u "xxxx:xxxx" "https://repo.symphony.com/artifactory/api/plugins/execute/cleanup?params=months=4|repos=cip-local-dev"
curl -X POST -v -u "xxxx:xxxx" "https://repo.symphony.com/artifactory/api/plugins/execute/cleanup?params=months=4|repos=sbe-local-dev"
curl -X POST -v -u "xxxx:xxxx" "https://repo.symphony.com/artifactory/api/plugins/execute/cleanup?params=months=4|repos=cip-local-dev-complete"
curl -X POST -v -u "xxxx:xxxx" "https://repo.symphony.com/artifactory/api/plugins/execute/cleanup?params=months=4|repos=dir-local-dev"
