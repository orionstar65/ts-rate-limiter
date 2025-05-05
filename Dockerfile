ARG DOCKER_PLATFORM="linux/amd64"
ARG GCLOUD_PROJECT="operations-214718"
ARG NODE_VERSION="22"

FROM --platform=${DOCKER_PLATFORM} us-docker.pkg.dev/${GCLOUD_PROJECT}/chainguardremote/pryon/node:${NODE_VERSION} AS node

# Construct the filesystem
WORKDIR /app
COPY . .

# Install from package.json
USER root
RUN npm install

# Run node server
USER node
CMD [ "tsx" ]
