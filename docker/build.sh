#!/bin/bash

# Exit if any of the intermediate steps fail
set -e

source ${BITBUCKET_CLONE_DIR:-.}/docker/profile.sh

bitbucket_build() {
    # Bitbucket build
    docker build ${BITBUCKET_CLONE_DIR}                   \
        --tag $DOCKER_IMAGE                               \
        --platform linux/amd64                            \
        --label build_at="$(date -u)"                     \
        --label build_by=bitbucket                        \
        --label build_image="${DOCKER_IMAGE}"             \
        --label build_tag="${BITBUCKET_TAG}"              \
        --label git_branch="${BITBUCKET_BRANCH}"          \
        --label git_commit="${BITBUCKET_COMMIT}"          \
        --label git_project="${BITBUCKET_PROJECT_KEY}"    \
        --label git_repo="${BITBUCKET_REPO_FULL_NAME}"    \
        --label git_repo_slug="${BITBUCKET_SLUG}"

    check_return
}

if [ $CI ]; then
    bitbucket_build
fi
