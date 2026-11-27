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
# easier to save the output as it comes no?
terraform apply -auto-approve | tee ../evidence/terraform_apply.txt
cd ..
echo "terraform ran. (I think... Who knows \-_-/)"

echo "starting Ansible"
ansible-playbook -i ansible/inventory.ini ansible/site.yml
echo "Wow, it actually deployed"

echo "Starting Ansible run 2"
# ansible gets fussy if I don't use this exact format for running it a second time
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
  | tee evidence/ansible_run2.txt
echo "Wow, it actually deployed the second time"
