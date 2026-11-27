#!/bin/bash
set -e

# docker builder. what else would this do?
echo "initialising Docker"
docker build -t net2008-pa3:1.0 -f app/Dockerfile .
echo "it built."

# initialisation for terraform. why are there so many steps ;-;
echo "initialising terraform"
cd infra
terraform init -upgrade
terraform validate
terraform apply -auto-approve
cd ..
echo "terraform ran. (I think... Who knows \-_-/)"

echo "starting Ansible"
ansible-playbook -i ansible/inventory.ini ansible/site.yml
echo "Wow, it actually deployed"
