# CIS Levels - what Level 1 vs Level 2 means

The CIS Red Hat Enterprise Linux 9 Benchmark groups recommendations into
two profiles. This repository maps them to two playbooks.

## Level 1 - practical, prudent baseline

Intended for essentially every system. Level 1 findings address
high-impact risks with low operational friction:

- remove insecure services (telnet, rsh, tftp, talk)
- restrict SSH (no root login, sane timeouts, limited auth attempts)
- disable IPv4 forwarding, ICMP redirects, and source routing
- restrict dmesg and kernel pointers
- baseline audit rules for identity, time, and permission changes
- deny-by-default firewall with SSH as the only baseline service

Safe default for production fleets.

## Level 2 - high-security environment

For environments with stricter requirements, where security outweighs
usability or functionality on specific services. Applied on top of
Level 1 by `playbooks/hardening_cis_level2.yml`:

- `kernel_disable_ipv6: true` - disable IPv6 entirely (breaks IPv6
  networking on the host; only for hosts that do not use it)
- `kernel_kptr_restrict: "2"` - strictest kernel pointer restriction
  (harder troubleshooting, some observability tools lose detail)
- stricter SSH (`MaxAuthTries 3`, TCP/agent forwarding disabled) -
  can break port-forwarding workflows and agent-based tooling
- `auditd_immutable: true` (`-e 2`) - audit rules cannot be changed
  until reboot; changing the ruleset later requires downtime

## Security vs usability trade-offs

| Control                       | Security gain                        | Usability cost                                |
| ----------------------------- | ------------------------------------ | --------------------------------------------- |
| PasswordAuthentication no     | blocks password guessing outright    | needs key distribution for every account      |
| Disable IPv6                  | shrinks attack surface               | unusable on IPv6-only networks                |
| kptr_restrict=2               | hides kernel pointers from non-root  | harder debugging with some tooling            |
| Immutable audit rules         | tamper-resistant audit trail         | rule changes need a reboot                    |
| No TCP forwarding             | blocks SSH tunneling                 | breaks legitimate tunnel use cases            |

## Recommendation

1. Apply Level 1 everywhere.
2. Run `scripts/openscap_scan.sh` and fix failed rules with documented
   exceptions where they are not applicable.
3. Pilot Level 2 on a small group, watch for breakage for a full
   business cycle, then roll it out to hosts that tolerate it.
