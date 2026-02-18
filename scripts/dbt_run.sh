#!/bin/bash

dbt_command=$1
export DBT_SSL_NO_VERIFY=1
docker run --rm   --network=host   -v /root/pyenv/dbt_demo/target:/root/pyenv/dbt_demo/target  vrajni/docker_dbt_demo "$dbt_command --debug"