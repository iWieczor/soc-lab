# Plans

Work postponed for later. Remove an item in the pull request that completes it.

## Wazuh installation

- Check Sigma rules, YAML decoders and rule testing in the Wazuh 5 documentation.
- Shorten data retention, because the disk is small and raw events will be on.
- Check memory and swap use under load.

## Group Policy

- Audit new USB devices (event 6416).

## Wazuh agents

- Detect changes to `authorized_keys` on the Wazuh server (T1098.004).
- Close ports 1514 and 1515 if Wazuh 5 agents do not need them.

## Repository

- Import the `protect-main` ruleset into OpenTofu.
- Require the `ansible-lint` check before merging.
- Move addresses shared by several roles to `group_vars/all/main.yml` when
  DC01 is added.
