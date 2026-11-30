#!/bin/bash
set -euxo pipefail

# Install Docker on Amazon Linux 2023
dnf install -y docker

# Enable Docker and start it now
systemctl enable --now docker

# Download the Nginx image
docker pull nginx:1.30.8

# Start Nginx in a Docker container
docker run \
  --name nginx-web \
  --detach \
  --publish 80:80 \
  --restart unless-stopped \
  nginx:1.30.8