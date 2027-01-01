# Architecture

## Overview

This repository applies CIS-aligned hardening to RHEL 9 hosts through
idempotent Ansible roles, verifies the result with OpenSCAP, and provides
a documented path for Red Hat Insights Advisor remediations.

## Components diagram

```
                 +--------------------------------------+
                 |            Controller node           |
                 |                                      |
                 |  ansible.cfg   inventory/hosts.ini   |
                 |  group_vars/all.yml (policy knobs)   |
                 |                                      |
                 |  playbooks/site.yml                  |
                 |     |- hardening_cis_level1.yml      |
                 |     '- hardening_cis_level2.yml      |
                 |     '- insights_remediation.yml      |
                 +------------------+-------------------+
                                    |
                                    | SSH (22), become: sudo
                                    v
                 +--------------------------------------+
                 |           RHEL 9 target host         |
                 |                                      |
                 |  sshd_config.d/50-hardening.conf     |
                 |  /etc/sysctl.d/90-cis-hardening.conf |
                 |  /etc/audit/rules.d/50-cis-baseline  |
                 |  firewalld (ssh-only baseline)       |
                 |  removed legacy packages             |
                 |  /etc/motd + /etc/issue              |
                 +------------------+-------------------+
                                    |
                                    | verification / follow-up
                                    v
        +---------------------------+--------------------------+
        |                                                      |
        |  scripts/openscap_scan.sh -> ARF + HTML report       |
        |  scripts/remediate_from_insights.sh                  |
        |       -> Advisor playbook -> --check -> apply        |
        +------------------------------------------------------+
```

## Data flow

1. **Policy** - `group_vars/all.yml` holds the knobs (safe defaults).
2. **Apply** - the orchestrator (`site.yml`) imports the Level 1 and
   Level 2 playbooks; each playbook maps roles to hosts with tags.
3. **Enforce** - each role writes config with `mode`/`validate` and
   notifies its handler (restart sshd, restart auditd, reload sysctl,
   restart firewalld).
4. **Verify** - run `scripts/openscap_scan.sh` on a target to produce an
   ARF + HTML report of the CIS profile.
5. **Extend** - export Advisor remediation playbooks and apply them with
   `scripts/remediate_from_insights.sh` (dry run first, then apply).

## Role inventory

| Role                | Purpose                                          | Key outputs                                    |
| ------------------- | ------------------------------------------------ | ---------------------------------------------- |
| `ssh_hardening`     | CIS-aligned sshd drop-in, `sshd -t` validated    | `/etc/ssh/sshd_config.d/50-hardening.conf`     |
| `kernel_parameters` | sysctl hardening (IPv4/IPv6, kptr, dumpable)     | `/etc/sysctl.d/90-cis-hardening.conf`          |
| `firewalld_baseline`| deny-by-default firewall, SSH-only baseline      | permanent + runtime firewalld rules            |
| `auditd_config`     | auditd install, config, CIS baseline rules       | `/etc/audit/rules.d/50-cis-baseline.rules`     |
| `packages_blacklist`| removes telnet/rsh/tftp/talk (+ optional vsftpd) | package state                                  |
| `motd_banner`       | authorized-use banners                           | `/etc/motd`, `/etc/issue`                      |

## Design decisions

- **Drop-in over rewrite** - sshd settings go into a dedicated
  `sshd_config.d` file, keeping the distribution-managed `sshd_config`
  intact and easy to roll back.
- **Validate everything** - the sshd drop-in is validated with
  `sshd -t -f %s` before activation; sysctl values are applied by the
  `ansible.posix.sysctl` module and reloaded once per play.
- **Levels as playbooks, not forks** - Level 2 is a separate playbook
  that tightens role variables, so Level 1 users never get Level 2
  behavior accidentally.
