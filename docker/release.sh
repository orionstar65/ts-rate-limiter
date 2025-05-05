#!/bin/bash

# Exit if any of the intermediate steps fail
set -e

source ${BITBUCKET_CLONE_DIR:-.}/docker/profile.sh

bitbucket_release() {
    docker push ${DOCKER_IMAGE}
    check_return

    # "main" releases "latest" tag
    if [ "${BITBUCKET_BRANCH}" == "main" ]; then
        tag="${DOCKER_REPOSITORY}:latest"
        gcloud artifacts docker tags add "${DOCKER_IMAGE}" "${tag}"

    # "tag" releases the version as a tag (v1.0.1, etc.)
    elif [ "${BITBUCKET_TAG}" ]; then
        tag="${DOCKER_REPOSITORY}:${BITBUCKET_TAG}"
        gcloud artifacts docker tags add "${DOCKER_IMAGE}" "${tag}"
    fi
}

if [ $CI ]; then
    bitbucket_release
fi
