#!/usr/bin/env bash
# Create the lab CA (once) and a TLS certificate for the MikroTik API.
# Private keys stay outside the repository.
set -euo pipefail
umask 077

router_ip="${1:-10.50.0.1}"
pki_dir="${SOC_LAB_PKI:-$HOME/.local/share/soc-lab-pki}"
repo_dir="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$pki_dir" "$repo_dir/ansible/files"
cd "$pki_dir"

if [[ ! -s soc-lab-ca.crt ]]; then
  openssl genrsa -aes256 -out soc-lab-ca.key 4096
  openssl req -x509 -new -key soc-lab-ca.key -sha256 -days 3650 \
    -subj "/CN=soc-lab-ca" \
    -addext "basicConstraints=critical,CA:TRUE" \
    -addext "keyUsage=critical,keyCertSign,cRLSign" \
    -out soc-lab-ca.crt
fi

openssl genrsa -traditional -out soc-mikrotik.key 2048
openssl req -new -key soc-mikrotik.key -subj "/CN=soc-mikrotik" -out soc-mikrotik.csr
openssl x509 -req -in soc-mikrotik.csr -CA soc-lab-ca.crt -CAkey soc-lab-ca.key \
  -CAcreateserial -days 825 -sha256 -out soc-mikrotik.crt \
  -extfile <(printf '%s\n' \
    "basicConstraints=critical,CA:FALSE" \
    "keyUsage=critical,digitalSignature,keyEncipherment" \
    "extendedKeyUsage=serverAuth" \
    "subjectAltName=IP:${router_ip}" \
    "subjectKeyIdentifier=hash" \
    "authorityKeyIdentifier=keyid")

openssl verify -x509_strict -CAfile soc-lab-ca.crt soc-mikrotik.crt
install -m 644 soc-lab-ca.crt "$repo_dir/ansible/files/soc-lab-ca.crt"
echo "Certificate files: $pki_dir"
