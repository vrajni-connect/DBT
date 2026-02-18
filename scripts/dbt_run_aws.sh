#!/bin/bash

dbt_command=$1
export DBT_SSL_NO_VERIFY=1

docker run --rm \
    --network=host \
    -v /root/pyenv/dbt_demo/target:/root/pyenv/dbt_demo/target \
    -e AWS_ACCESS_KEY_ID="" \
    -e AWS_SECRET_ACCESS_KEY="" \
    -e AWS_DEFAULT_REGION="us-east-1" vrajni/docker_dbt_demo "$dbt_command --debug"