# Architecture

## Overview

This repository implements a two-stage bare-metal workflow: **Terraform** provisions a Debian 12 VM on Proxmox with cloud-init SSH key injection, then **Ansible** applies host hardening (SSH, UFW, fail2ban).

```mermaid
flowchart TB
  Dev[Operator_workstation] -->|API_token| TF[Terraform_bpg_proxmox]
  TF -->|clone_cloud_init| VM[Debian_12_VM]
  VM -->|SSH_key_only| ANS[Ansible_playbook]
  ANS --> SSH[ssh_hardening_role]
  ANS --> UFW[ufw_role]
  ANS --> F2B[fail2ban_role]
  SSH --> Host[Hardened_host]
  UFW --> Host
  F2B --> Host
```

## Terraform layer

| Component | Purpose |
|-----------|---------|
| `terraform/modules/debian-vm` | Reusable Proxmox VM module (clone template, cloud-init user + SSH key) |
| `terraform/examples/minimal` | Reference root module wiring provider + module |
| Provider | [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox/latest) |

### Proxmox API authentication

Terraform reads four values (via `terraform.tfvars` or `TF_VAR_*`):

| Variable | Description |
|----------|-------------|
| `PM_API_URL` / `pm_api_url` | Proxmox API endpoint (`https://<host>:8006/api2/json`) |
| `PM_USER` / `pm_user` | Token owner (`terraform@pam`) |
| `PM_TOKEN_ID` / `pm_token_id` | Token name |
| `PM_TOKEN_SECRET` / `pm_token_secret` | Token secret (never commit) |

The provider combines user, token ID, and secret into `api_token = "user@realm!tokenid=secret"`.

### VM provisioning flow

1. Clone a pre-built Debian 12 cloud-init template (`template_vm_id`).
2. Attach virtio NIC, SCSI disk, and QEMU guest agent.
3. Cloud-init creates `cloud_init_user` with the supplied SSH public key only (no password).
4. Optional static IPv4 via `ipv4_address` / `ipv4_gateway`; otherwise DHCP.

## Ansible layer

| Role | Hardening action |
|------|------------------|
| `ssh_hardening` | `PermitRootLogin no`, password auth off, pubkey only, idle timeout |
| `ufw` | Default deny incoming, allow SSH from `ufw_admin_cidr` |
| `fail2ban` | `sshd` jail with systemd backend |

Playbook entry point: `ansible/playbooks/harden-debian.yml`.

## Security model

- **No credentials in git** — only `*.example` files and documentation.
- **Production secrets** — use Ansible Vault (`ansible-vault encrypt`) for inventory vars or external secret stores.
- **Change control** — always run `ansible-playbook --check --diff` before apply.
- **Network scope** — UFW restricts SSH to an admin CIDR; adjust per environment.

## CI validation

GitHub Actions validate syntax without touching a live cluster:

- `terraform fmt -check`, `terraform validate`, `tflint`
- `ansible-lint` against roles and playbooks

## Prerequisites (lab)

1. Proxmox VE 7.x/8.x with API token scoped to VM clone + config.
2. Debian 12 cloud-init template (e.g. from `qm create` + `cloud-init` drive or vendor image).
3. Terraform >= 1.5, Ansible >= 2.15, `community.general` collection.

## Out of scope (v2 ideas)

- Remote Terraform state (S3, HTTP backend)
- Automated Ansible run post-apply (null_resource / pipeline)
- CIS benchmark full profile / auditd rules
