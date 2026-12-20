#!/usr/bin/env bash

# This script publishes locally generated artifacts to the server.
# It assumes a ssh connection can be established.
# It does nothing on branches other than "main".

set -e

SERVER_HOSTNAME=cerif2@cerif2.eu
TARGET_DIR=$( sed -n -e '/a doap:Project/s/^<https:\/\/w3id\.org\/cerif2\([^>]*\)> .*/\1/p' cerif2.ttl )
if [ "X${TARGET_DIR:0:1}" != "X/" ] ; then
  echo >>/dev/stderr "It looks like we can't extract an https://w3id.org/cerif2/... base URI for this module"
  exit 1;
fi;

if [ "$(git branch --show-current)" == "main" ] ; then
  if [ "$(basename $( pwd ) )" == "CERIF-Core" ] ; then
    ln -sf core.ttl serializations/RDF/index.ttl
    ln -sf core.owl serializations/RDF/index.owl
    rsync -v -hhh --links --checksum --delay-updates serializations/RDF/index.* serializations/RDF/core.* serializations/RDF/per-class/* $SERVER_HOSTNAME:/var/www/cerif2.eu$TARGET_DIR
  else
    ln -sf module.ttl serializations/RDF/index.ttl
    ln -sf module.owl serializations/RDF/index.owl
    rsync -v -hhh --links --checksum --delay-updates serializations/RDF/index.* serializations/RDF/module.* serializations/RDF/per-class/* $SERVER_HOSTNAME:/var/www/cerif2.eu$TARGET_DIR
  fi
else
  echo >>/dev/stderr "Not on the main branch, not deploying, but attempting a connection"
  ssh $SERVER_HOSTNAME echo 'Hello, world!'
fi
