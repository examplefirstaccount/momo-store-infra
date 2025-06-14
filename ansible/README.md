# Ansible for Momo Store

```sh
# Set up Kubernetes cluster
ansible-playbook -i inventory/production.yml playbooks/k8s_cluster_setup.yml

# Set up Vault
ansible-playbook -i inventory/production.yml playbooks/vault_setup.yml

# Set up Nexus
ansible-playbook -i inventory/production.yml playbooks/nexus_setup.yml

# Set up Dev stand
ansible-playbook -i inventory/production.yml playbooks/dev_stand_setup.yml
```
