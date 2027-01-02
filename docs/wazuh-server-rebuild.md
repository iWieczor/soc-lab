# Rebuilding the Wazuh server

Use this after replacing the disk or reinstalling the system. Installation
erases the whole disk.

## Check the BIOS settings

Press F10 during startup.

- Legacy Support: Disabled
- Secure Boot: Enabled
- After Power Loss: On
- Integrated Graphics: Force, with UMA Frame Buffer Size set to 256M. The
  Auto setting reserves 1 GB of RAM for graphics.

## Install Ubuntu Server 24.04

1. Verify the ISO signature and checksum, then write it to a USB drive.
2. Connect the server to one of ports 2-5 on the router. Press F9 during
   startup and choose the USB drive.
3. Set the static address 10.50.0.10/24, with 10.50.0.1 as gateway and DNS.
4. Use the entire disk with LVM and without encryption.
5. Increase `ubuntu-lv` to its maximum size. The default is about half the disk.
6. Set the server name to `soc-wazuh` and install the OpenSSH server.

The installer also creates a 4 GB swap file.

## Allow the laptop key

1. Remove the old host key: `ssh-keygen -R 10.50.0.10`.
2. Read the new host key fingerprint on the server console:
   `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
3. Run `ssh-copy-id -i ~/.ssh/id_ed25519_soc_wazuh.pub igr@10.50.0.10` and
   compare the fingerprint.
4. Check that `~/.ssh/config` on the laptop contains:

       Host soc-wazuh
           HostName 10.50.0.10
           User igr
           IdentityFile ~/.ssh/id_ed25519_soc_wazuh
           IdentitiesOnly yes

## Apply the configuration

1. Run `ansible-playbook playbooks/wazuh.yml -K` from the `ansible` directory.
2. Run it again. It must show `changed=0`.
3. Check that `ssh -o PubkeyAuthentication=no soc-wazuh` is refused.

## Log in to Wazuh

The playbook also installs Wazuh. The installer log is in
`/var/log/wazuh-install.log`.

1. Read the generated `admin` password on the server. It is in
   `/etc/wazuh-indexer/export/credentials.env`, readable only by root.
2. Save it in the password manager, never in this repository.
3. Open `https://10.50.0.10` on the laptop and log in as `admin`.

## Apply the retention policies to existing indexes

Ansible sets the policies for new indexes only. After the first installation
or a retention change, run these requests once in Dev Tools:

    POST _plugins/_ism/change_policy/.ds-wazuh-events-raw-v5-*
    {"policy_id": "stream-raw-events-policy"}

    POST _plugins/_ism/change_policy/.ds-wazuh-events-v5-*
    {"policy_id": "stream-events-policy"}

    POST _plugins/_ism/change_policy/.ds-wazuh-findings-v5-*
    {"policy_id": "stream-findings-policy"}

Do not restart the server until this request shows "Managed by Ansible" for
every index. It can take up to an hour:

    GET _plugins/_ism/explain/.ds-wazuh-*-v5-*?show_policy=true&filter_path=*.policy.description
