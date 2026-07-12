# Runbook

End-to-end procedure: provision a Debian 12 VM on Proxmox, then harden it with Ansible.

## 1. Prerequisites

- Proxmox cluster with a **Debian 12 cloud-init template** (note its VM ID).
- API token with permissions to clone VMs on the target node.
- Your SSH **public** key on the workstation.
- Tools: Terraform >= 1.5, Ansible >= 2.15.

Install Ansible collections:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

## 2. Configure Terraform

```bash
cd terraform/examples/minimal
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — use placeholder values from the example only in docs;
# in your lab, set real PM_* values and ssh_public_key.
```

Alternatively export environment variables:

```bash
export TF_VAR_pm_api_url="https://pve.lab.example:8006/api2/json"
export TF_VAR_pm_user="terraform@pam"
export TF_VAR_pm_token_id="automation"
export TF_VAR_pm_token_secret="<secret>"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
```

## 3. Plan and apply

```bash
terraform init
terraform plan
terraform apply
```

**Expected plan output (abbreviated):**

```
Plan: 1 to add, 0 to change, 0 to destroy.

  # module.debian_vm.proxmox_virtual_environment_vm.debian will be created
  + resource "proxmox_virtual_environment_vm" "debian" {
      + name      = "debian12-hardened"
      + node_name = "pve1"
      ...
    }
```

**Expected apply output:**

```
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:
ansible_host = "192.168.1.50"
vm_id = 150
```

Wait for the QEMU guest agent to report an IP, or use the static address you configured.

Verify SSH (key-only):

```bash
ssh debian@192.168.1.50
```

## 4. Configure Ansible inventory

```bash
cd ../../../ansible
cp inventory/example.ini inventory/production.ini
```

Set `ansible_host` to the Terraform `ansible_host` output and `ufw_admin_cidr` to your admin network.

## 5. Dry-run hardening (required)

```bash
ansible-playbook -i inventory/production.ini playbooks/harden-debian.yml --check --diff
```

**Expected:** task list shows pending changes for `sshd_config`, UFW rules, and fail2ban jail file. No errors from `sshd -t`.

## 6. Apply hardening

```bash
ansible-playbook -i inventory/production.ini playbooks/harden-debian.yml
```

## 7. Verify

```bash
# Root login should fail
ssh root@192.168.1.50

# UFW status
ssh debian@192.168.1.50 'sudo ufw status verbose'

# fail2ban sshd jail
ssh debian@192.168.1.50 'sudo fail2ban-client status sshd'
```

**Expected UFW snippet:**

```
Default: deny (incoming), allow (outgoing)
To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    192.168.1.0/24
```

## 8. Destroy (optional)

```bash
cd ../terraform/examples/minimal
terraform destroy
```

## Troubleshooting

| Symptom | Check |
|---------|-------|
| API 401 | Token ID/secret and user format (`user@pam!tokenid=secret`) |
| Clone fails | Template VM ID, node name, storage free space |
| No IP in output | Guest agent enabled; wait or set static `ipv4_address` |
| Ansible unreachable | Security groups / Proxmox firewall / correct `ansible_host` |
| UFW locks you out | Console access via Proxmox; widen `ufw_admin_cidr` before apply |

## Production notes

- Store `PM_TOKEN_SECRET` in a secret manager; inject at runtime.
- Encrypt sensitive inventory with `ansible-vault`.
- Pin template and provider versions; review Proxmox token ACLs regularly.
