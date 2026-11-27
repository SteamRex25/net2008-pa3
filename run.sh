#!/bin/bash
set -e

# docker builder. what else would this do?
docker build -t net2008-pa3:1.0 -f app/Dockerfile .

# initialisation for terraform. why are there so many steps ;-;
cd infra
terraform init -upgrade
terraform validate
terraform apply -auto-approve
