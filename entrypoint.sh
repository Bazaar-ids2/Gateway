#!/bin/sh
envsubst < /kong/declarative/kong.yaml.template > /kong/declarative/kong.yaml
exec /docker-entrypoint.sh kong docker-start