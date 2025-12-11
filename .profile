#!/bin/bash

# Exit if any command fails
set -e

# The apt buildpack is first, so it installs in the deps/0 directory
#PATH="${PATH}:${HOME}/deps/0/bin"

function exit_with_failure() {
  echo "FAILURE: $1"
  exit 1
}

function command_exists() {
  command -v "$1" >/dev/null 2>&1
}

function get_db_configuration() {
  if [ "$DATABASE_URL" == "" ]; then
    echo "FATALITY: Subzero just froze you and smashed you cause you did not bind a database instance!"
    return
  fi
  export VAULT_PG_CONNECTION_URL="$DATABASE_URL"
}

echo "Getting database configuration for persistence"
get_db_configuration
