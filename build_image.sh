#!/bin/bash
source versions

# docker buildx build --cache-to type=gha --cache-from type=gha -f ../Dockerfile . -t citiustech/docker_image
docker buildx build --cache-to type=gha --cache-from type=gha . -t citiustech/docker_dbt_demo