#!/usr/bin/env bash
#
# Wrapping chain of commands to execute python module that collects metrics from minion's MongoDB.

cd "$(dirname "$0")" || exit

source venv-publish-mongo-db-metrics/bin/activate && python -m collect "$@" && deactivate