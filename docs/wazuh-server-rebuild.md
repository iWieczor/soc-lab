# Rebuilding the Wazuh server

Use this after replacing the disk or reinstalling the system. Installation
erases the whole disk.

## Install Ubuntu Server 24.04

1. Verify the ISO signature and checksum, then write it to a USB drive.
2. Connect the server to one of ports 2-5 on the router and boot in UEFI mode.
3. Set the static address 10.50.0.10/24, with 10.50.0.1 as gateway and DNS.
4. Use the entire disk with LVM and without encryption.
5. Increase `ubuntu-lv` to its maximum size. The default is about half the disk.
6. Set the server name to `soc-wazuh` and install the OpenSSH server.

## Allow the laptop key

1. Remove the old host key: `ssh-keygen -R 10.50.0.10`.
2. Read the new host key fingerprint on the server console:
   `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
3. Run `ssh-copy-id -i ~/.ssh/id_ed25519_soc_wazuh.pub igr@10.50.0.10` and
   compare the fingerprint.

## Apply the configuration

1. Run `ansible-playbook playbooks/wazuh.yml -K` from the `ansible` directory.
2. Run it again. It must show `changed=0`.
3. Check that `ssh -o PubkeyAuthentication=no soc-wazuh` is refused.
