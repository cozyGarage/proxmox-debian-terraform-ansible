#!/usr/bin/env bash
set -euo pipefail
cd /home/home/Projects/proxmox-debian-terraform-ansible
GH="/mnt/c/Program Files/GitHub CLI/gh.exe"
REPO="cozyGarage/proxmox-debian-terraform-ansible"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CRED_HELPER="${SCRIPT_DIR}/gh-git-credential.sh"

chmod +x "${CRED_HELPER}"

if ! "$GH" repo view "$REPO" >/dev/null 2>&1; then
  echo "Creating GitHub repository..."
  "$GH" repo create "$REPO" \
    --public \
    --description "Terraform Proxmox Debian 12 VM + Ansible hardening (SSH, UFW, fail2ban)"
fi

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${REPO}.git"

git -c "credential.helper=${CRED_HELPER}" push -u origin main

"$GH" repo view "$REPO" --json url -q .url
