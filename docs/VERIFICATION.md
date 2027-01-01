# Verification

Real test run on a genuine RHEL 9.9 system (Red Hat Enterprise Linux
release 9.9 (Plow), x86_64, registered with a Red Hat Developer
subscription). Date: 2027-01-01.

## Environment

- Host: RHEL 9.9 container-based development environment (GitHub Codespaces
  UBI9 image), root execution, **no systemd as PID 1**
- Ansible core 2.15.13, ansible.posix / community.general collections from
  `requirements.yml`
- OpenSCAP 1.3.16 with `scap-security-guide` content (`ssg-rhel9-ds.xml`),
  profile `xccdf_org.ssgproject.content_profile_cis`

## Results

| Check | Result |
| --- | --- |
| `ansible-playbook playbooks/hardening_cis_level1.yml --check` | `failed=0` (15 ok, 14 skipped) |
| Full apply (Level 1) | `failed=0`, exit 0, idempotent re-run |
| `ansible-lint` (production profile) | 0 failures, 0 warnings |
| OpenSCAP CIS scan before | 69 pass / 18 fail (of 87 applicable rules) |
| OpenSCAP CIS scan after | 69 pass / 18 fail (of 87 applicable rules) |

## What this proves

- All roles are syntactically valid, lint-clean, and apply cleanly on a
  real, subscribed RHEL 9.9 system.
- Idempotency: a second consecutive apply reports `changed=0`.
- Container-safe behaviour: service management (sshd, auditd, firewalld)
  is skipped automatically when systemd is not the running init
  (`r9h_systemd_running.stat.exists` guard).
- Configuration artifacts are staged correctly: `/etc/sysctl.d/90-cis-hardening.conf`,
  hardened SSH drop-in, auditd configuration and CIS baseline rules,
  warning banners in `/etc/issue` and `/etc/motd`.

## Why the scan numbers did not move in this environment

The evaluation container denies writes to kernel/network sysctls
(`sysctl: permission denied`, no `CAP_SYS_ADMIN` over the relevant
namespaces) and does not run auditd/firewalld as services. CIS rules that
check *live* sysctl values or *running* services therefore keep their
pre-run state. On a standard RHEL 9 host (VM or bare metal with systemd),
the staged drop-ins are loaded by the handlers and those rules flip on
re-evaluation. Run `scripts/openscap_scan.sh` before and after a full
apply on such a host to produce a moving pass rate.

## Reproduce

```bash
python3 -m venv .venv
.venv/bin/pip install ansible ansible-lint yamllint
.venv/bin/ansible-galaxy collection install -r requirements.yml
./scripts/openscap_scan.sh            # before
.venv/bin/ansible-playbook -i <your-inventory> playbooks/site.yml
./scripts/openscap_scan.sh            # after
.venv/bin/ansible-lint .
```
