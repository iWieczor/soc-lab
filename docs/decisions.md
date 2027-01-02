# Decisions

## RouterOS 6 stays

The hAP ac lite has 16 MB of flash, about 3 MB of it free. RouterOS 7 would
be a tight fit, so the router stays on the long-term 6.49 release.

Cost: RouterOS 6 accepts only RSA keys with SHA-1 signatures. The exception
is limited to this one host in the SSH and Ansible configuration.

## The main PC keeps access to the router only

It is a backup way in if the admin laptop fails. The firewall allows only
WinBox on the router. It has no access to Wazuh, because it also runs the
virtual machines used for attacks. The backup way in to Wazuh is a monitor
and keyboard.

Risk: the PC also runs the lab virtual machines. Passwords are not saved on
it, and clipboard and folder sharing stay off during attacks.

## Wazuh 5 instead of 4.14

My earlier project, wazuh-gcp, runs on 4.14. This lab uses 5.0 to learn the
new detection model based on Sigma rules.

## Ubuntu 24.04 for the Wazuh server

Wazuh 5 supports both 24.04 and 26.04. The older LTS is better known and
matches my wazuh-gcp project, so only one major component is new at a time.

## SSH with keys only

Password and root logins are off on the Wazuh server. If the laptop key is
lost, the way back in is a monitor and keyboard connected to the server.

## The domain will be lab.internal

The .internal suffix is reserved for private networks. The .local suffix
conflicts with multicast DNS.

## Events stay for 30 days, findings for 90

By default Wazuh deletes old data only after an index reaches 20 GB, which
may never happen in a small lab. Indexes now also roll over by age: every
7 days for events and every 30 days for findings. Daily rollover would create
too many small indexes for this server.
