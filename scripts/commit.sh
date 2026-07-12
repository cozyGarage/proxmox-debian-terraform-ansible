#!/usr/bin/env bash
set -euo pipefail
cd /home/home/Projects/proxmox-debian-terraform-ansible
export GIT_AUTHOR_NAME='Trung Nguyen'
export GIT_AUTHOR_EMAIL='sendtotrungnguyen@outlook.com'
export GIT_COMMITTER_NAME='Trung Nguyen'
export GIT_COMMITTER_EMAIL='sendtotrungnguyen@outlook.com'
git add -A
git commit -m "Fix ansible-lint compliance and validation tooling.

Align role variable prefixes, add galaxy meta authors, set ansible-lint
project_dir, format Terraform example, and add local validate script."
