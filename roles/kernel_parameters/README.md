# kernel_parameters role

Writes CIS-aligned kernel settings to `/etc/sysctl.d/90-cis-hardening.conf`
and reloads them safely (file first, single `sysctl --system` reload at the
end of the play).

Key controls:

- `net.ipv4.ip_forward=0` - no routing unless the host is a router
- `net.ipv4.conf.all.rp_filter=1` - reverse path filtering (anti-spoofing)
- `net.ipv4.conf.all.accept_redirects=0` - ignore ICMP redirects
- `fs.suid_dumpable=0` - no core dumps of setuid programs
- `kernel.dmesg_restrict=1` - dmesg restricted to privileged users
- `kernel.kptr_restrict=1` (Level 1) / `2` (Level 2)

## Level 2 options

Set in `playbooks/hardening_cis_level2.yml`:

- `kernel_parameters_disable_ipv6: true` - disables IPv6 entirely; only for hosts
  that genuinely do not use it (containers, pure-IPv4 workloads)
- `kernel_parameters_kptr_restrict: "2"` - strongest kernel pointer restriction

## Rollback

Remove `/etc/sysctl.d/90-cis-hardening.conf` and run `sysctl --system`
after restoring any prior values, or redeploy with your previous variable
set.
