# Rebuilding the MikroTik

Use this after a factory reset. The result is the same router as before,
configured from this repository.

## Before the reset

1. Save an encrypted backup and download it to the laptop.
2. Check that `ansible-playbook playbooks/mikrotik.yml --check` shows `changed=0`.

## Reset and bootstrap

1. Reset the router to its default configuration.
2. Connect the laptop by cable to one of ports 2-5. Keep Wi-Fi connected.
3. Log in with `ssh admin@192.168.88.1` and set a password with `/password`.
4. Activate the Ansible venv and run `./scripts/bootstrap_mikrotik.sh`.
5. Disconnect the cable from the laptop.
6. Remove the old host key: `ssh-keygen -R 10.50.0.1`.
7. Log in once with `ssh soc-mikrotik` to accept the new host key.

## Apply the configuration

1. Run `ansible-playbook playbooks/mikrotik.yml`.
2. Run it again with `--check`. It must show `changed=0`.
3. Delete `auto-before-reset.backup` from the router.
