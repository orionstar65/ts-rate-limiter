#!/bin/bash

# Exit if any of the intermediate steps fail
set -e

PACKAGE_NAME=$(npm run get:name --silent) || ""
PACKAGE_VERSION=$(npm run get:semver --silent) || ""
PACKAGE_HOME_PAGE=$(npm run get:home --silent) || ""

echo "---"
echo "- package:"
echo "    name: $PACKAGE_NAME"
echo "    version: $PACKAGE_VERSION"
echo "    homepage: $PACKAGE_HOME_PAGE"
echo "---"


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

    export SECRETS_PATH="/var/secrets"
    export GOOGLE_APPLICATION_CREDENTIALS="/var/secrets/gcloud/pryon-helm2/credentials.json"

    # gcloud credentials
    echo "${SA_PRYON_HELM2_GCLOUD_API_KEYFILE}" |
        base64 --decode > "/var/secrets/gcloud/pryon-helm2/credentials.json"

    # list secrets
    ls -R /var/secrets
}

# gcloud Variables / Login
export CLOUDSDK_ARTIFACTS_REPOSITORY="pryon-ui-library"
export CLOUDSDK_ARTIFACTS_LOCATION="us-central1"
export CLOUDSDK_CORE_DISABLE_PROMPTS=1
export CLOUDSDK_CORE_PROJECT="${GCLOUD_PROJECT:-operations-214718}"
export GOOGLE_NPM_REGISTRY="${CLOUDSDK_ARTIFACTS_LOCATION}-npm.pkg.dev"

# Read more about the variables that are accessible in Bitbucket Pipelines
# during $CI.
#
#    https://support.atlassian.com/bitbucket-cloud/docs/variables-and-secrets/
#
if [ $CI ]; then
    export PATH="/usr/bin:$PATH"
    bitbucket_secrets
    gcloud auth activate-service-account --key-file="${GOOGLE_APPLICATION_CREDENTIALS}"
fi

export NPM_TOKEN=$(gcloud auth print-access-token)
export NPM_REGISTRY="https://${GOOGLE_NPM_REGISTRY}/${CLOUDSDK_CORE_PROJECT}/${CLOUDSDK_ARTIFACTS_REPOSITORY}/"

