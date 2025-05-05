#!/bin/bash

# Exit if any of the intermediate steps fail
set -e

check_return() {
    retval=$?
    if [ $retval -ne 0 ]; then
        echo "Error: $retval"
        exit $retval
    fi
}

# Configure gcloud
bitbucket_secrets() {
    mkdir -p "/var/secrets/gcloud/pryon-helm2"
    mkdir -p "/var/secrets/pryoninc.sharepoint.com"

    export SECRETS_PATH="/var/secrets"
    export GOOGLE_APPLICATION_CREDENTIALS="/var/secrets/gcloud/pryon-helm2/credentials.json"

    # gcloud credentials
    echo "${SA_PRYON_HELM2_GCLOUD_API_KEYFILE}" |
        base64 --decode > "/var/secrets/gcloud/pryon-helm2/credentials.json"
    echo "${SA_PRYONINC_SHAREPOINT_COM}" |
        base64 --decode > "/var/secrets/pryoninc.sharepoint.com/credentials.json"

    # list secrets
    ls -R /var/secrets
}

# gcloud Variables / Login
export CLOUDSDK_ARTIFACTS_REPOSITORY="pryon-ui-library"
export CLOUDSDK_ARTIFACTS_LOCATION="us-central1"
export CLOUDSDK_CORE_DISABLE_PROMPTS=1
export CLOUDSDK_CORE_PROJECT="${GCLOUD_PROJECT:-operations-214718}"
export GOOGLE_NPM_REGISTRY="${CLOUDSDK_ARTIFACTS_LOCATION}-npm.pkg.dev"

# Docker Variables

export NPM_REGISTRY="https://${GOOGLE_NPM_REGISTRY}/${CLOUDSDK_CORE_PROJECT}/${CLOUDSDK_ARTIFACTS_REPOSITORY}/"

# TODO: Support multiple image builds.
#
#   Probably best to create a `pipeline.sh` file that `source` imports the rest
#   of the pipeline step code and loops over variables. (Keeps it decoupled from
#   the implementation of the steps.)
#
if [ $CI ]; then
    export PATH="/usr/bin:$PATH"

    bitbucket_secrets
    gcloud auth activate-service-account --key-file="${GOOGLE_APPLICATION_CREDENTIALS}"
fi

export NPM_TOKEN=$(gcloud auth print-access-token)

# Read more about the variables that are accessible in Bitbucket Pipelines
# during $CI.
#
#    https://support.atlassian.com/bitbucket-cloud/docs/variables-and-secrets/
#
