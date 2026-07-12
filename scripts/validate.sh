#!/usr/bin/env bash
set -euo pipefail

cd ~/Projects/proxmox-debian-terraform-ansible
export PATH="$HOME/.local/bin:$PATH"

extract_zip() {
  python3 -c "import zipfile; zipfile.ZipFile('$1').extractall('$2')"
}

if ! command -v terraform >/dev/null 2>&1; then
  TF_VER=1.9.8
  curl -fsSL "https://releases.hashicorp.com/terraform/${TF_VER}/terraform_${TF_VER}_linux_amd64.zip" -o /tmp/terraform.zip
  extract_zip /tmp/terraform.zip /tmp
  mkdir -p ~/.local/bin
  mv /tmp/terraform ~/.local/bin/terraform
  chmod +x ~/.local/bin/terraform
fi

if ! command -v tflint >/dev/null 2>&1; then
  TFLINT_VER=0.54.0
  curl -fsSL "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VER}/tflint_linux_amd64.zip" -o /tmp/tflint.zip
  extract_zip /tmp/tflint.zip /tmp
  mv /tmp/tflint ~/.local/bin/tflint
  chmod +x ~/.local/bin/tflint
fi

if ! command -v ansible-lint >/dev/null 2>&1; then
  python3 -m pip install --user --break-system-packages ansible ansible-lint 2>/dev/null \
    || python3 -m pip install --user ansible ansible-lint
fi

echo "=== terraform fmt -check ==="
terraform fmt -check -recursive terraform
echo "FMT: PASS"

echo "=== terraform init/validate ==="
cd terraform/examples/minimal
terraform init -backend=false
terraform validate
echo "VALIDATE: PASS"

echo "=== tflint ==="
cd ../..
tflint --init
tflint --recursive
echo "TFLINT: PASS"

echo "=== ansible-lint ==="
cd ~/Projects/proxmox-debian-terraform-ansible
ansible-galaxy collection install -r ansible/requirements.yml
ansible-lint
echo "ANSIBLE-LINT: PASS"
