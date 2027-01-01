#!/usr/bin/env bash
# Prepare a factory-reset MikroTik for Ansible: account, SSH key, TLS
# certificate, lab address and access from the admin laptop.
# Run it over a cable in LAN ports 2-5, with the Ansible venv active.
set -euo pipefail
umask 077

router="${1:-192.168.88.1}"
laptop_ip="192.168.0.31"
lab_address="10.50.0.1/24"
ssh_key="$HOME/.ssh/soc-lab-mikrotik.pub"
pki_dir="${SOC_LAB_PKI:-$HOME/.local/share/soc-lab-pki}"
repo_dir="$(cd "$(dirname "$0")/.." && pwd)"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

api_password="$(cd "$repo_dir/ansible" \
  && ansible-vault view inventory/group_vars/mikrotik/vault.yml 2>/dev/null \
  | sed -n 's/^vault_mikrotik_api_password: "\(.*\)"$/\1/p')"
if [[ -z "$api_password" ]]; then
  echo "Cannot read the API password from Ansible Vault" >&2
  exit 1
fi

cp "$pki_dir/soc-mikrotik.crt" "$pki_dir/soc-mikrotik.key" "$work_dir/"
cp "$ssh_key" "$work_dir/soc-mikrotik-ssh.pub"

cat > "$work_dir/soc-mikrotik-bootstrap.rsc" <<RSC
/user group add name=automation policy=ssh,read,write,test,api
/user add name=ansible group=automation address=$laptop_ip/32 password="$api_password"
/user ssh-keys import public-key-file=soc-mikrotik-ssh.pub user=ansible
/certificate import file-name=soc-mikrotik.crt passphrase=""
/certificate import file-name=soc-mikrotik.key passphrase=""
/certificate set [find common-name=soc-mikrotik] name=soc-mikrotik
/ip address add address=$lab_address interface=bridge
/ip firewall filter add chain=input action=accept protocol=tcp src-address=$laptop_ip in-interface-list=WAN dst-port=22,8291,8729 comment="lab: laptop to MikroTik" place-before=[find comment="defconf: drop all not coming from LAN"]
/ip service set api-ssl certificate=soc-mikrotik tls-version=only-1.2 address=$laptop_ip/32 disabled=no
RSC

# The router has a new host key after a reset and is connected by cable,
# so its key is accepted for this run only.
ssh_options=(-o StrictHostKeyChecking=accept-new -o "UserKnownHostsFile=$work_dir/known_hosts")

echo "Uploading files (admin password, 1 of 2)"
scp "${ssh_options[@]}" "$work_dir"/soc-mikrotik* "admin@$router:/"

echo "Running the bootstrap (admin password, 2 of 2)"
# Uploaded files contain secrets, so they are removed even after an error.
result="$(ssh "${ssh_options[@]}" "admin@$router" \
  ':do {/import file-name=soc-mikrotik-bootstrap.rsc; :put "BOOTSTRAP OK"} on-error={:put "BOOTSTRAP FAILED"}; /file remove [find name~"soc-mikrotik"]')"
echo "$result"
[[ "$result" == *"BOOTSTRAP OK"* ]]
