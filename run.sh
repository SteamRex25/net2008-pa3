#!/bin/bash
set -euo pipefail

# docker builder. what else would this do?
echo "initialising Docker"
docker build -t net2008-pa3:1.0 -f app/Dockerfile .
echo "it built."

# initialisation for terraform. why are there so many steps ;-;
echo "initialising terraform"
terraform -chdir=infra init -upgrade
terraform -chdir=infra validate
# easier to get the info as the command runs
# had to redo the terraform call because later parts didn't work with what I had
terraform -chdir=infra apply -auto-approve \
    | tee evidence/terraform_apply.txt
STUDENT_ID_LAST4=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)
echo "terraform ran. (I think... Who knows \-_-/)"

echo "starting Ansible"
ansible-playbook -i ansible/inventory.ini ansible/site.yml
echo "Wow, it actually deployed"

echo "Starting Ansible run 2"
# ansible gets fussy if I don't use this exact format for running it a second time
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
  | tee evidence/ansible_run2.txt
echo "Wow, it actually deployed the second time"
# these two save the file contents
echo "grabbing report"
python3 tools/check_report.py "$REPORT_URL" \
    | tee evidence/check_report.txt

curl -fsS "${REPORT_URL}/summary.json" \
    -o evidence/summary.json
