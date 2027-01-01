# auditd_config role

Installs `auditd`, deploys a CIS-aligned `/etc/audit/auditd.conf`, and
installs baseline rules in `/etc/audit/rules.d/50-cis-baseline.rules`
(identity changes, time changes, login/session events, permission
modifications, sudoers, audit configuration).

Rule changes are loaded with `augenrules --load`; the auditd service
handler restarts the daemon where permitted.

## Level 2 option

`auditd_config_immutable: true` appends `-e 2` to the rules, making them
immutable until reboot. Only enable after the ruleset is stable, or
changing rules will require a reboot.

## Rollback

```bash
mv /etc/audit/rules.d/50-cis-baseline.rules /root/50-cis-baseline.rules.bak
augenrules --load
```

Then restore any previous `/etc/audit/auditd.conf` from backup and
restart auditd (or reboot if rules were deployed immutable).
