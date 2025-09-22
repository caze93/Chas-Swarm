#!/usr/bin/env bash
#
# Source this file to set up the remote terraform state

export GITLAB_ACCESS_TOKEN=$(pass Chas/gitlab.com/terraform-api-rw-token)
export HCLOUD_TOKEN=$(pass Chas/Hetzner/swarm/terraform-token)
export HETZNER_DNS_API_TOKEN=$(pass Chas/Hetzner/ramiro.caceres@chasacademy.se/DOE/hetzner-dns-token-gitlab)
export TF_STATE_NAME=default
terraform init \
          -backend-config="address=https://gitlab.com/api/v4/projects/61794978/terraform/state/$TF_STATE_NAME" \
          -backend-config="lock_address=https://gitlab.com/api/v4/projects/61794978/terraform/state/$TF_STATE_NAME/lock" \
          -backend-config="unlock_address=https://gitlab.com/api/v4/projects/61794978/terraform/state/$TF_STATE_NAME/lock" \
          -backend-config="username=ramiro.caceres" \
          -backend-config="password=$GITLAB_ACCESS_TOKEN" \
          -backend-config="lock_method=POST" \
          -backend-config="unlock_method=DELETE" \
          -backend-config="retry_wait_min=5"

export ANSIBLE_HOST_KEY_CHECKING=false
