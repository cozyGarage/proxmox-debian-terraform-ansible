#!/usr/bin/env bash
set -euo pipefail
cd /home/home/Projects/proxmox-debian-terraform-ansible
export GIT_AUTHOR_NAME='Trung Nguyen'
export GIT_AUTHOR_EMAIL='sendtotrungnguyen@outlook.com'
export GIT_COMMITTER_NAME='Trung Nguyen'
export GIT_COMMITTER_EMAIL='sendtotrungnguyen@outlook.com'
git add -A
git commit -m "Add GitHub push helpers and ignore local validation venv."
