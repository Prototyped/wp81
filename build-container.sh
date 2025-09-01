#!/bin/bash

set -euxo pipefail

# Build needs privilege, so we need to allow RUN --security=insecure.
# Instructions found at https://stackoverflow.com/a/72342814

docker buildx create --driver-opt image=moby/buildkit:master  \
                     --use --name insecure-builder \
                     --buildkitd-flags '--allow-insecure-entitlement security.insecure'
docker buildx use insecure-builder
docker buildx build --allow security.insecure --load --platform=linux/386 -t ghcr.io/prototyped/wp81 "$(dirname "$0")"
docker buildx rm insecure-builder
