# RHEL 9 Hardening Automation

![ansible-lint](https://img.shields.io/badge/lint-ansible--lint-informational)
![yamllint](https://img.shields.io/badge/lint-yamllint-informational)
![license](https://img.shields.io/badge/license-MIT-green)
![platform](https://img.shields.io/badge/platform-RHEL%209-red)

Ansible automation that hardens Red Hat Enterprise Linux 9 systems toward the
[CIS Red Hat Enterprise Linux 9 Benchmark](https://www.cisecurity.org/cis-benchmarks)
(Level 1 and Level 2 profiles), with a documented integration path for
Red Hat Insights Advisor remediation playbooks.

## Problem statement

Manual hardening of RHEL 9 servers against the CIS benchmark is repetitive,
error-prone, and inconsistent across fleets. This repository turns the most
impactful baseline controls into idempotent Ansible roles so the same policy
can be applied to one node or one thousand, verified with OpenSCAP, and
extended with vendor-generated remediations from Red Hat Insights.

## Quickstart

```bash
# 1. Clone and prepare the Python tooling
git clone https://github.com/Dirgtim/rhel9-hardening.git
cd rhel9-hardening
python3 -m venv .venv
.venv/bin/pip install --upgrade pip ansible ansible-lint yamllint

# 2. Install required collections
.venv/bin/ansible-galaxy collection install -r requirements.yml

# 3. Create your inventory
cp inventory/hosts.ini.example inventory/hosts.ini
# edit inventory/hosts.ini with your targets

# 4. Review and adjust configuration knobs
$EDITOR group_vars/all.yml

# 5. Dry run, then apply
.venv/bin/ansible-playbook -i inventory/hosts.ini playbooks/site.yml --check --diff
.venv/bin/ansible-playbook -i inventory/hosts.ini playbooks/site.yml
```

> **Safety note (SSH):** the `ssh_hardening` role validates every generated
> configuration with `sshd -t` before it is activated. Keep your current SSH
> session open while running the playbook, and read
> `roles/ssh_hardening/README.md` for the documented rollback path before
> your first run.

## Architecture

```
+---------------------------------------------------------------+
|                        Controller node                        |
|  ansible-playbook                                             |
|      |                                                        |
|      |  playbooks/site.yml                                    |
|      |     |- hardening_cis_level1.yml                        |
|      |     '- hardening_cis_level2.yml                        |
|      v                                                        |
|  +----------------------- roles ------------------------+     |
|  | ssh_hardening | kernel_parameters | firewalld_baseline|    |
|  | auditd_config | packages_blacklist| motd_banner        |    |
|  +--------------------------------------------------------+    |
+------------------------------|--------------------------------+
                               | SSH (port 22)
                               v
+---------------------------------------------------------------+
|                     RHEL 9 target hosts                       |
|  sshd_config.d drop-in   /etc/sysctl.d/90-cis-hardening.conf  |
|  /etc/audit/rules.d/     firewalld zones/services             |
|  removed legacy packages /etc/motd + /etc/issue               |
|                                                               |
|  scripts/openscap_scan.sh  -> CIS profile scan (ARF + HTML)   |
|  scripts/remediate_from_insights.sh -> Insights Advisor flow  |
+---------------------------------------------------------------+
```

## Requirements

- Ansible Core >= 2.14 on the controller
- Collections: `ansible.posix`, `community.general`, `ansible.utils`
  (`ansible-galaxy collection install -r requirements.yml`)
- Target hosts: RHEL 9 (also works on rebuild distributions), Python 3 on
  the managed node, an account with privilege escalation (sudo)
- Optional: `scap-security-guide` and `openscap-scanner` packages on the
  target for OpenSCAP scans; `insights-client` for the Insights flow

## Usage

Run everything (Level 1 + Level 2):

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yml
```

Run only the Level 1 baseline:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/hardening_cis_level1.yml
```

Run a single domain using tags:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yml --tags ssh
# available tags: hardening, ssh, audit, network, packages, always
```

### OpenSCAP verification

```bash
./scripts/openscap_scan.sh <target-host>
```

Generates an ARF result file and an HTML report and prints a pass-rate
summary. See `docs/OPENSCAP.md`; example reports in `docs/examples/` are
clearly marked **ILLUSTRATIVE SAMPLE** and were not produced on a real
system.

### Red Hat Insights remediations

`playbooks/insights_remediation.yml` and
`scripts/remediate_from_insights.sh` provide the framework for applying
Advisor-generated remediation playbooks. See `docs/INSIGHTS.md`.

## CIS Levels explained

- **Level 1** - practical, prudent baseline. Fixes the highest-impact,
  lowest-friction findings. Safe for nearly all environments; some findings
  may require a documented business exception (for example, keeping
  password authentication for a break-glass account).
- **Level 2** - high-security environment. Adds stricter controls
  (for example, disabling IPv6 where unused, stricter SSH forwarding
  policy, immutable audit rules). Expect functional trade-offs; review
  `docs/CIS-LEVELS.md` before enabling it in production.

## Disclaimer

This project is an independent, community-maintained automation framework.
It is **not** certified by, affiliated with, or endorsed by the Center for
Internet Security, Red Hat, or GitHub. CIS benchmark alignment is an
engineering target, not a compliance certification; always validate changes
on non-production systems first. Use at your own risk under the terms of
the MIT license.

## License

Released under the [MIT License](LICENSE). Copyright (c) Dirgtim.
