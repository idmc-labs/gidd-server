#!/bin/bash -e

DOCKER_IMAGE=${DOCKER_IMAGE?error}

BRANCH_NAME=$(git rev-parse --abbrev-ref HEAD | sed 's|:|-|' | tr '[:upper:]' '[:lower:]' | sed 's/\//-/g' | sed 's/_/-/g' | cut -c1-100 | sed 's/-*$//')
GIT_HASH=$(git rev-parse --short HEAD | head -c7)
DOCKER_TAG="$BRANCH_NAME.c$(echo $GIT_HASH)"

set -x

docker compose build

docker tag gidd-server/server:latest $DOCKER_IMAGE:$DOCKER_TAG

docker push $DOCKER_IMAGE:$DOCKER_TAG

echo "Tagged image: $DOCKER_IMAGE:$DOCKER_TAG"
