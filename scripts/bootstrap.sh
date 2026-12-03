#!/bin/bash
# Create the bucket and the VM from this repo. Does not commit to the config repo.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOFU="${TOFU:-$HOME/iac-demo/bin/tofu}"
KEY_JSON="${KEY_JSON:-$HOME/iac-demo/authorized_key.json}"
STATIC_KEY="${STATIC_KEY:-$HOME/iac-demo/static-key.txt}"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/iac-demo}"
FOLDER_ID="${FOLDER_ID:-b1g5aisnnnal6qqesrkc}"
SA_ID="${SA_ID:-aje58264u156q3ar3rd3}"
BUCKET="${BUCKET:-timurtimergalin-iac-demo-tfstate}"
SECRETS="$ROOT/secrets"

if [[ ! -x "$TOFU" ]]; then
  echo "OpenTofu 1.12.1 is required at $TOFU" >&2
  exit 1
fi

mkdir -p "$SECRETS"
chmod 700 "$SECRETS"
ln -sfn "$KEY_JSON" "$ROOT/infra/yc-sa-key.json"
ln -sfn "$KEY_JSON" "$ROOT/infra/state/yc-sa-key.json"

ACCESS_KEY="$(sed -n '1p' "$STATIC_KEY" | tr -d '[:space:]')"
SECRET_KEY="$(sed -n '2p' "$STATIC_KEY" | tr -d '[:space:]')"
SSH_PUBLIC="$(cat "${SSH_KEY}.pub")"

umask 077
cat > "$SECRETS/state.auto.tfvars" <<EOF
folder_id           = "$FOLDER_ID"
sa_key_file         = "$ROOT/infra/state/yc-sa-key.json"
bucket_name         = "$BUCKET"
storage_access_key  = "$ACCESS_KEY"
storage_secret_key  = "$SECRET_KEY"
EOF

cat > "$SECRETS/infra.auto.tfvars" <<EOF
folder_id           = "$FOLDER_ID"
zone                = "ru-central1-a"
service_account_id  = "$SA_ID"
ssh_public_key      = "$SSH_PUBLIC"
EOF

cat > "$SECRETS/backend_override.tf" <<EOF
terraform {
  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    bucket                      = "$BUCKET"
    key                         = "infra/terraform.tfstate"
    region                      = "ru-central1"
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
EOF

export TOFU_CLI_CONFIG_FILE="$ROOT/tofurc"
export AWS_ACCESS_KEY_ID="$ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$SECRET_KEY"
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_RESPONSE_CHECKSUM_VALIDATION=when_required

"$TOFU" -chdir="$ROOT/infra/state" init -input=false
"$TOFU" -chdir="$ROOT/infra/state" apply -input=false -auto-approve -var-file="$SECRETS/state.auto.tfvars"

cp "$SECRETS/backend_override.tf" "$ROOT/infra/backend_override.tf"
"$TOFU" -chdir="$ROOT/infra" init -input=false -reconfigure
"$TOFU" -chdir="$ROOT/infra" apply -input=false -auto-approve -var-file="$SECRETS/infra.auto.tfvars"

"$TOFU" -chdir="$ROOT/infra" output
