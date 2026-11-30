#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in dev|prod) ;; *) echo 'Usage : bash scripts/init.sh dev|prod' >&2; exit 1 ;; esac
cd "$(dirname "$0")/../envs/$1"
cp -n terraform.tfvars.example terraform.tfvars
terraform fmt -check
terraform init -input=false -lockfile=readonly -backend-config="bucket=${STATE_BUCKET:?Définir STATE_BUCKET}"
terraform validate
