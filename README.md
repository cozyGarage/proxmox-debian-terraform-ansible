# proxmox-debian-terraform-ansible

[![Terraform Validate](https://github.com/cozyGarage/proxmox-debian-terraform-ansible/actions/workflows/terraform-validate.yml/badge.svg)](https://github.com/cozyGarage/proxmox-debian-terraform-ansible/actions/workflows/terraform-validate.yml)
[![Ansible Lint](https://github.com/cozyGarage/proxmox-debian-terraform-ansible/actions/workflows/ansible-lint.yml/badge.svg)](https://github.com/cozyGarage/proxmox-debian-terraform-ansible/actions/workflows/ansible-lint.yml)

Terraform + Ansible workflow for provisioning a **Debian 12** VM on **Proxmox VE** with cloud-init SSH key injection, then applying baseline host hardening (SSH, UFW, fail2ban).

Built as a portfolio infrastructure sandbox — CI validates syntax; apply against your own lab cluster.

## What this demonstrates

| Layer | Signal |
|-------|--------|
| **IaC** | Reusable Proxmox Terraform module (`bpg/proxmox`) |
| **Immutable bootstrap** | Cloud-init user + SSH public key, no password auth |
| **Configuration management** | Idempotent Ansible roles with `--check --diff` workflow |
| **Security** | Root SSH disabled, UFW default deny, fail2ban sshd jail |
| **CI** | `terraform validate`, `tflint`, `ansible-lint` |

## Architecture

```
Terraform (Proxmox API)  →  Debian 12 VM (cloud-init SSH key)
         ↓
Ansible hardening playbook  →  ssh_hardening + ufw + fail2ban
```

See [docs/architecture.md](docs/architecture.md) for diagrams and component detail.

## Repository layout

```
├── terraform/modules/debian-vm/     # Proxmox VM module
├── terraform/examples/minimal/      # Example root module + tfvars.example
├── ansible/playbooks/harden-debian.yml
├── ansible/roles/{ssh_hardening,ufw,fail2ban}/
├── ansible/inventory/example.ini
├── docs/{architecture,runbook}.md
└── .github/workflows/               # CI lint & validate
```

## Quick start

### 1. Proxmox API credentials

Create an API token in Proxmox (Datacenter → Permissions → API Tokens). Required values:

| Variable | Example | Notes |
|----------|---------|-------|
| `PM_API_URL` | `https://pve.lab:8006/api2/json` | API endpoint |
| `PM_USER` | `terraform@pam` | Token owner |
| `PM_TOKEN_ID` | `automation` | Token name |
| `PM_TOKEN_SECRET` | *(secret)* | **Never commit** — use env or `terraform.tfvars` locally |

```bash
export TF_VAR_pm_api_url="https://pve.lab:8006/api2/json"
export TF_VAR_pm_user="terraform@pam"
export TF_VAR_pm_token_id="automation"
export TF_VAR_pm_token_secret="<your-secret>"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
```

Copy and edit the example tfvars:

```bash
cd terraform/examples/minimal
cp terraform.tfvars.example terraform.tfvars   # gitignored
```

### 2. Provision the VM

```bash
terraform init
terraform plan
terraform apply
```

Note the `ansible_host` output once the guest agent reports an IP.

### 3. Harden with Ansible

```bash
cd ../../../ansible
ansible-galaxy collection install -r requirements.yml
cp inventory/example.ini inventory/lab.ini
# Set ansible_host and ufw_admin_cidr in lab.ini

ansible-playbook -i inventory/lab.ini playbooks/harden-debian.yml --check --diff
ansible-playbook -i inventory/lab.ini playbooks/harden-debian.yml
```

Full step-by-step with expected outputs: [docs/runbook.md](docs/runbook.md).

## Prerequisites

- Proxmox VE 7.x/8.x with a **Debian 12 cloud-init template**
- Terraform >= 1.5
- Ansible >= 2.15 + `community.general` collection
- SSH key pair on your workstation

## Security

- **No real credentials** in this repository — only `*.example` files.
- Use **Ansible Vault** for production inventory secrets ([vault.yml.example](ansible/inventory/vault.yml.example)).
- Always dry-run: `ansible-playbook --check --diff` before apply.
- Restrict Proxmox API tokens to the minimum VM clone/configure scope.

## Local validation

```bash
# Terraform
cd terraform/examples/minimal && terraform init -backend=false && terraform validate
cd ../../ && tflint --init && tflint --recursive

# Ansible
pip install ansible ansible-lint
ansible-galaxy collection install -r ansible/requirements.yml
ansible-lint
```

## CI

| Workflow | Checks |
|----------|--------|
| `terraform-validate.yml` | `terraform fmt -check`, `validate`, `tflint` |
| `ansible-lint.yml` | `ansible-lint` on playbooks and roles |

## Lab note

If you do not run a home Proxmox cluster, the module is still useful as reference IaC — CI proves syntactic correctness. Document your own `terraform plan` output in issues/PRs without exposing hostnames or tokens.

## License

MIT — see [LICENSE](LICENSE) if present; otherwise treat as open example code.

## Author

[cozyGarage](https://github.com/cozyGarage) — Platform & Data Engineer portfolio project.
