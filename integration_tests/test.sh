#!/bin/bash

tofu init
tofu apply

echo "[all]" > inventory
tofu output -json > tmp.json
for i in `jq -r 'keys[]' tmp.json`; do
    jq -r --arg key "$i" '.[$key].value' tmp.json | tr -d '\n' >> inventory
    if [[ "$i" =~ ubuntu.* ]]; then
        echo " ansible_user=ubuntu" >> inventory
    else # RHEL
        echo " ansible_user=ec2-user" >> inventory
    fi
done
sleep 30

ansible-playbook -i inventory test.ansible.yml
tofu destroy
rm inventory tmp.json